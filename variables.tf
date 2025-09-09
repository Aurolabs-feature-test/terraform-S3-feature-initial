# Core bucket configuration
variable "enable_bucket_creation" {
  description = "Enable or disable S3 bucket creation"
  type        = bool
  default     = true
}

variable "bucket_name" {
  description = "Name of the S3 bucket. If not provided, Terraform generates a unique name"
  type        = string
  default     = null
}

variable "bucket_name_prefix" {
  description = "Prefix for generating unique bucket name. Cannot be used with bucket_name"
  type        = string
  default     = null
}

variable "aws_region" {
  description = "AWS region where the S3 bucket will be created. Uses provider default if not specified"
  type        = string
  default     = null
}

variable "resource_tags" {
  description = "Key-value map of tags to assign to the S3 bucket"
  type        = map(string)
  default     = {}
}

variable "allow_force_destroy" {
  description = "Allow deletion of bucket with objects. WARNING: Objects will be permanently lost"
  type        = bool
  default     = false
}

# Access control configuration
variable "bucket_acl" {
  description = "Canned ACL to apply to the bucket. Conflicts with bucket_grant"
  type        = string
  default     = null
}

variable "bucket_grant" {
  description = "ACL policy grants. Conflicts with bucket_acl"
  type        = any
  default     = []
}

variable "bucket_owner" {
  description = "Bucket owner's display name and ID. Conflicts with bucket_acl"
  type        = map(string)
  default     = {}
}

variable "expected_bucket_owner" {
  description = "The account ID of the expected bucket owner"
  type        = string
  default     = null
}

# Object ownership and public access
variable "enable_object_ownership" {
  description = "Whether to manage S3 Bucket Ownership Controls"
  type        = bool
  default     = false
}

variable "object_ownership_type" {
  description = "Object ownership setting. Valid values: BucketOwnerEnforced, BucketOwnerPreferred, ObjectWriter"
  type        = string
  default     = "BucketOwnerEnforced"
}

variable "enable_public_access_block" {
  description = "Enable public access block configuration"
  type        = bool
  default     = true
}

variable "block_public_acls" {
  description = "Whether Amazon S3 should block public ACLs for this bucket"
  type        = bool
  default     = true
}

variable "block_public_policy" {
  description = "Whether Amazon S3 should block public bucket policies for this bucket"
  type        = bool
  default     = true
}

variable "ignore_public_acls" {
  description = "Whether Amazon S3 should ignore public ACLs for this bucket"
  type        = bool
  default     = true
}

variable "restrict_public_buckets" {
  description = "Whether Amazon S3 should restrict public bucket policies for this bucket"
  type        = bool
  default     = true
}

# Versioning configuration
variable "version_configuration" {
  description = "Bucket versioning settings"
  type        = map(string)
  default     = {}
}

# Encryption configuration
variable "encryption_configuration" {
  description = "Server-side encryption configuration for the bucket"
  type        = any
  default     = {}
}

variable "enable_object_lock" {
  description = "Whether S3 bucket should have Object Lock configuration enabled"
  type        = bool
  default     = false
}

# Performance configuration
variable "transfer_acceleration" {
  description = "Transfer acceleration status for the bucket. Valid values: Enabled, Suspended"
  type        = string
  default     = null
}

variable "payment_requester" {
  description = "Who pays for S3 data transfer costs. Valid values: BucketOwner, Requester"
  type        = string
  default     = null
}



# CORS configuration
variable "cors_configuration" {
  description = "Cross-Origin Resource Sharing (CORS) rules configuration"
  type        = any
  default     = []
}

# Lifecycle configuration
variable "lifecycle_configuration" {
  description = "Object lifecycle management configuration"
  type        = any
  default     = []
}

# Logging configuration
variable "access_logging" {
  description = "Server access logging configuration for the bucket"
  type        = any
  default     = {}
}

# Policy attachment flags
variable "enable_tls_policy" {
  description = "Enable policy to require latest TLS version for bucket access"
  type        = bool
  default     = false
}

variable "enable_access_log_policy" {
  description = "Enable S3 server access log delivery policy for the bucket"
  type        = bool
  default     = false
}

variable "enable_elb_log_policy" {
  description = "Enable ELB access log delivery policy for the bucket"
  type        = bool
  default     = false
}

variable "enable_lb_log_policy" {
  description = "Enable ALB/NLB access log delivery policy for the bucket"
  type        = bool
  default     = false
}

variable "enable_cloudtrail_policy" {
  description = "Enable CloudTrail log delivery policy for the bucket"
  type        = bool
  default     = false
}

variable "enable_secure_transport_policy" {
  description = "Enable policy to deny non-SSL transport to the bucket"
  type        = bool
  default     = false
}

variable "enable_custom_policy" {
  description = "Enable custom bucket policy attachment"
  type        = bool
  default     = false
}

variable "custom_policy" {
  description = "Custom bucket policy JSON document"
  type        = string
  default     = null
}

# Directory bucket configuration
variable "is_directory_bucket" {
  description = "Create S3 directory bucket for high-performance workloads"
  type        = bool
  default     = false
}

variable "is_table_bucket" {
  description = "Create S3 table bucket for analytics workloads (Apache Iceberg, Delta Lake, Hudi)"
  type        = bool
  default     = false
}

variable "data_redundancy_type" {
  description = "Data redundancy for directory bucket. Valid values: SingleAvailabilityZone"
  type        = string
  default     = null
}

variable "bucket_type" {
  description = "Bucket type for directory bucket. Valid values: Directory"
  type        = string
  default     = "Directory"
}

variable "availability_zone_id" {
  description = "Availability Zone ID or Local Zone ID for directory bucket"
  type        = string
  default     = null
}

variable "zone_type" {
  description = "Location type for directory bucket. Valid values: AvailabilityZone, LocalZone"
  type        = string
  default     = null
}