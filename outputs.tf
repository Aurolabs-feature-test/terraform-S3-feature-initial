output "bucket_id" {
  description = "The unique identifier of the created S3 bucket"
  value       = try(aws_s3_bucket.primary_bucket[0].id, aws_s3_directory_bucket.directory_bucket[0].bucket, "")
}

output "bucket_arn" {
  description = "Amazon Resource Name (ARN) of the S3 bucket"
  value       = try(aws_s3_bucket.primary_bucket[0].arn, "")
}

output "bucket_domain_name" {
  description = "Global domain name of the S3 bucket"
  value       = try(aws_s3_bucket.primary_bucket[0].bucket_domain_name, "")
}

output "bucket_regional_domain_name" {
  description = "Region-specific domain name of the S3 bucket for CloudFront origins"
  value       = try(aws_s3_bucket.primary_bucket[0].bucket_regional_domain_name, "")
}

output "bucket_hosted_zone_id" {
  description = "The Route 53 Hosted Zone ID for this bucket's region"
  value       = try(aws_s3_bucket.primary_bucket[0].hosted_zone_id, "")
}

output "bucket_lifecycle_rules" {
  description = "The lifecycle rules of the bucket, if configured"
  value       = try(aws_s3_bucket_lifecycle_configuration.lifecycle_config[0].rule, "")
}

output "bucket_region" {
  description = "The AWS region where this bucket resides"
  value       = try(aws_s3_bucket.primary_bucket[0].bucket_region, "")
}



output "bucket_versioning_status" {
  description = "The versioning status of the bucket"
  value       = try(aws_s3_bucket_versioning.bucket_versioning[0].versioning_configuration[0].status, null)
}

output "directory_bucket_name" {
  description = "Name of the S3 directory bucket for high-performance workloads"
  value       = try(aws_s3_directory_bucket.directory_bucket[0].bucket, null)
}

output "directory_bucket_arn" {
  description = "ARN of the S3 directory bucket"
  value       = try(aws_s3_directory_bucket.directory_bucket[0].arn, null)
}

output "table_bucket_name" {
  description = "Name of the S3 table bucket for analytics workloads"
  value       = try(aws_s3_directory_bucket.table_bucket[0].bucket, null)
}

output "table_bucket_arn" {
  description = "ARN of the S3 table bucket"
  value       = try(aws_s3_directory_bucket.table_bucket[0].arn, null)
}

output "bucket_encryption_algorithm" {
  description = "The server-side encryption algorithm used by the bucket"
  value       = try(aws_s3_bucket_server_side_encryption_configuration.encryption_config[0].rule[0].apply_server_side_encryption_by_default[0].sse_algorithm, null)
}
