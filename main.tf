# Data sources for AWS account and region information
data "aws_region" "bucket_region" {
  region = var.aws_region
}

data "aws_canonical_user_id" "bucket_owner" {
  count = local.should_create_bucket && local.enable_bucket_acl && try(var.bucket_owner["id"], null) == null ? 1 : 0
}

data "aws_caller_identity" "account" {}
data "aws_partition" "aws_partition" {}

# Local values for bucket configuration
locals {
  should_create_bucket = var.enable_bucket_creation
  enable_bucket_acl = (var.bucket_acl != null && var.bucket_acl != "null") || length(local.bucket_grants) > 0
  
  should_attach_policy = var.enable_tls_policy || var.enable_access_log_policy || var.enable_elb_log_policy || var.enable_lb_log_policy || var.enable_cloudtrail_policy || var.enable_secure_transport_policy || var.enable_custom_policy

  # JSON decode configuration variables for Terragrunt compatibility
  bucket_grants = try(jsondecode(var.bucket_grant), var.bucket_grant)
  cors_configuration = try(jsondecode(var.cors_configuration), var.cors_configuration)
  lifecycle_configuration = try(jsondecode(var.lifecycle_configuration), var.lifecycle_configuration)
}

# Primary S3 bucket resource
resource "aws_s3_bucket" "primary_bucket" {
  count = local.should_create_bucket && !var.is_directory_bucket ? 1 : 0

  region = var.aws_region

  bucket        = var.bucket_name
  bucket_prefix = var.bucket_name_prefix

  force_destroy       = var.allow_force_destroy
  object_lock_enabled = var.enable_object_lock
  tags                = var.resource_tags
}

# S3 directory bucket for high-performance workloads
resource "aws_s3_directory_bucket" "directory_bucket" {
  count = local.should_create_bucket && var.is_directory_bucket && !var.is_table_bucket ? 1 : 0

  region = var.aws_region

  bucket          = "${var.bucket_name}--${var.availability_zone_id}--x-s3"
  data_redundancy = var.data_redundancy_type
  force_destroy   = var.allow_force_destroy
  type            = var.bucket_type

  location {
    name = var.availability_zone_id
    type = var.zone_type
  }

  tags = var.resource_tags
}

# S3 table bucket for analytics workloads
resource "aws_s3_directory_bucket" "table_bucket" {
  count = local.should_create_bucket && var.is_table_bucket ? 1 : 0

  region = var.aws_region

  bucket          = "${var.bucket_name}--${var.availability_zone_id}--x-s3"
  data_redundancy = "SingleAvailabilityZone"
  force_destroy   = var.allow_force_destroy
  type            = "Directory"

  location {
    name = var.availability_zone_id
    type = "AvailabilityZone"
  }

  tags = var.resource_tags
}

# Bucket logging configuration
resource "aws_s3_bucket_logging" "bucket_logging" {
  count = local.should_create_bucket && length(keys(var.access_logging)) > 0 && !var.is_directory_bucket ? 1 : 0

  region = var.aws_region
  bucket = aws_s3_bucket.primary_bucket[0].id

  target_bucket = var.access_logging["target_bucket"]
  target_prefix = var.access_logging["target_prefix"]
}

# Bucket ACL configuration
resource "aws_s3_bucket_acl" "bucket_acl" {
  count = local.should_create_bucket && local.enable_bucket_acl && !var.is_directory_bucket ? 1 : 0

  region = var.aws_region
  bucket = aws_s3_bucket.primary_bucket[0].id
  expected_bucket_owner = var.expected_bucket_owner

  acl = var.bucket_acl == "null" ? null : var.bucket_acl

  dynamic "access_control_policy" {
    for_each = length(local.bucket_grants) > 0 ? [true] : []

    content {
      dynamic "grant" {
        for_each = local.bucket_grants

        content {
          permission = grant.value.permission

          grantee {
            type          = grant.value.type
            id            = try(grant.value.id, null)
            uri           = try(grant.value.uri, null)
            email_address = try(grant.value.email, null)
          }
        }
      }

      owner {
        id           = try(var.bucket_owner["id"], data.aws_canonical_user_id.bucket_owner[0].id)
        display_name = try(var.bucket_owner["display_name"], null)
      }
    }
  }

  depends_on = [aws_s3_bucket_ownership_controls.bucket_ownership]
}



# Versioning configuration
resource "aws_s3_bucket_versioning" "bucket_versioning" {
  count = local.should_create_bucket && length(keys(var.version_configuration)) > 0 && !var.is_directory_bucket ? 1 : 0

  region = var.aws_region
  bucket = aws_s3_bucket.primary_bucket[0].id
  expected_bucket_owner = var.expected_bucket_owner

  versioning_configuration {
    status = try(var.version_configuration["enabled"] ? "Enabled" : "Suspended", "Enabled")
    mfa_delete = try(var.version_configuration["mfa_delete"] ? "Enabled" : "Disabled", null)
  }
}

# Server-side encryption configuration
resource "aws_s3_bucket_server_side_encryption_configuration" "encryption_config" {
  count = local.should_create_bucket && length(keys(var.encryption_configuration)) > 0 ? 1 : 0

  region = var.aws_region
  bucket = var.is_directory_bucket ? aws_s3_directory_bucket.directory_bucket[0].bucket : aws_s3_bucket.primary_bucket[0].id
  expected_bucket_owner = var.expected_bucket_owner

  dynamic "rule" {
    for_each = try(flatten([var.encryption_configuration["rule"]]), [])

    content {
      bucket_key_enabled = try(rule.value.bucket_key_enabled, null)

      dynamic "apply_server_side_encryption_by_default" {
        for_each = try([rule.value.apply_server_side_encryption_by_default], [])

        content {
          sse_algorithm     = apply_server_side_encryption_by_default.value.sse_algorithm
          kms_master_key_id = try(apply_server_side_encryption_by_default.value.kms_master_key_id, null)
        }
      }
    }
  }
}

# Transfer acceleration configuration
resource "aws_s3_bucket_accelerate_configuration" "acceleration_config" {
  count = local.should_create_bucket && var.transfer_acceleration != null && !var.is_directory_bucket ? 1 : 0

  region = var.aws_region
  bucket = aws_s3_bucket.primary_bucket[0].id
  expected_bucket_owner = var.expected_bucket_owner

  status = title(lower(var.transfer_acceleration))
}

# Request payment configuration
resource "aws_s3_bucket_request_payment_configuration" "payment_config" {
  count = local.should_create_bucket && var.payment_requester != null && !var.is_directory_bucket ? 1 : 0

  region = var.aws_region
  bucket = aws_s3_bucket.primary_bucket[0].id
  expected_bucket_owner = var.expected_bucket_owner

  payer = lower(var.payment_requester) == "requester" ? "Requester" : "BucketOwner"
}

# CORS configuration
resource "aws_s3_bucket_cors_configuration" "cors_config" {
  count = local.should_create_bucket && length(local.cors_configuration) > 0 && !var.is_directory_bucket ? 1 : 0

  region = var.aws_region
  bucket = aws_s3_bucket.primary_bucket[0].id
  expected_bucket_owner = var.expected_bucket_owner

  dynamic "cors_rule" {
    for_each = local.cors_configuration

    content {
      id              = try(cors_rule.value.id, null)
      allowed_methods = cors_rule.value.allowed_methods
      allowed_origins = cors_rule.value.allowed_origins
      allowed_headers = try(cors_rule.value.allowed_headers, null)
      expose_headers  = try(cors_rule.value.expose_headers, null)
      max_age_seconds = try(cors_rule.value.max_age_seconds, null)
    }
  }
}

# Lifecycle configuration
resource "aws_s3_bucket_lifecycle_configuration" "lifecycle_config" {
  count = local.should_create_bucket && length(local.lifecycle_configuration) > 0 ? 1 : 0

  region = var.aws_region
  bucket = var.is_directory_bucket ? aws_s3_directory_bucket.directory_bucket[0].bucket : aws_s3_bucket.primary_bucket[0].id
  expected_bucket_owner = var.expected_bucket_owner

  dynamic "rule" {
    for_each = local.lifecycle_configuration

    content {
      id     = try(rule.value.id, null)
      status = try(rule.value.enabled ? "Enabled" : "Disabled", "Enabled")

      dynamic "expiration" {
        for_each = try(flatten([rule.value.expiration]), [])
        content {
          date = try(expiration.value.date, null)
          days = try(expiration.value.days, null)
        }
      }

      dynamic "transition" {
        for_each = try(flatten([rule.value.transition]), [])
        content {
          date          = try(transition.value.date, null)
          days          = try(transition.value.days, null)
          storage_class = transition.value.storage_class
        }
      }
    }
  }

  depends_on = [aws_s3_bucket_versioning.bucket_versioning]
}

# Public access block
resource "aws_s3_bucket_public_access_block" "public_access_block" {
  count = local.should_create_bucket && var.enable_public_access_block && !var.is_directory_bucket ? 1 : 0

  region = var.aws_region
  bucket = aws_s3_bucket.primary_bucket[0].id

  block_public_acls       = var.block_public_acls
  block_public_policy     = var.block_public_policy
  ignore_public_acls      = var.ignore_public_acls
  restrict_public_buckets = var.restrict_public_buckets
}

# Bucket ownership controls
resource "aws_s3_bucket_ownership_controls" "bucket_ownership" {
  count = local.should_create_bucket && var.enable_object_ownership && !var.is_directory_bucket ? 1 : 0

  region = var.aws_region
  bucket = aws_s3_bucket.primary_bucket[0].id

  rule {
    object_ownership = var.object_ownership_type
  }

  depends_on = [
    aws_s3_bucket_public_access_block.public_access_block,
    aws_s3_bucket.primary_bucket
  ]
}