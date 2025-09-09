# Example usage of the Advanced S3 Bucket Module

# Basic private bucket with versioning
module "secure_storage_bucket" {
  source = "./terraform-S3"

  bucket_name = "my-secure-storage-bucket"
  bucket_acl  = "private"

  enable_object_ownership = true
  object_ownership_type   = "BucketOwnerEnforced"

  version_configuration = {
    enabled = true
  }

  encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
    }
  }

  resource_tags = {
    Environment = "production"
    Project     = "data-storage"
    Owner       = "platform-team"
  }
}

# Logging bucket with lifecycle management
module "application_logs_bucket" {
  source = "./terraform-S3"

  bucket_name = "application-logs-storage"
  
  allow_force_destroy = true
  
  enable_object_ownership = true
  object_ownership_type   = "BucketOwnerEnforced"

  enable_elb_log_policy = true
  enable_lb_log_policy  = true

  lifecycle_configuration = [
    {
      id     = "log_lifecycle"
      status = "Enabled"

      transition = [
        {
          days          = 30
          storage_class = "STANDARD_IA"
        },
        {
          days          = 90
          storage_class = "GLACIER"
        },
        {
          days          = 365
          storage_class = "DEEP_ARCHIVE"
        }
      ]

      expiration = {
        days = 2555  # 7 years retention
      }
    }
  ]

  resource_tags = {
    Environment = "production"
    Purpose     = "log-storage"
    Retention   = "7-years"
  }
}

# High-performance directory bucket
module "analytics_directory_bucket" {
  source = "./terraform-S3"

  bucket_name         = "analytics-data"
  is_directory_bucket = true
  
  availability_zone_id   = "ap-south-1a"
  zone_type             = "AvailabilityZone"
  data_redundancy_type  = "SingleAvailabilityZone"

  encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
    }
  }

  resource_tags = {
    Environment = "production"
    Project     = "analytics"
    Performance = "high-throughput"
  }
}