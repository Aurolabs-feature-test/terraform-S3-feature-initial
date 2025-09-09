variable "environment" {
  description = "Environment name"
  type        = string
  default     = "production"
}

variable "availability_zone_id" {
  description = "Availability Zone ID for table bucket"
  type        = string
  default     = "ap-south-1a"
}

variable "kms_key_id" {
  description = "KMS key ID for encryption"
  type        = string
  default     = null
}