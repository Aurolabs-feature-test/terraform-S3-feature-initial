output "secure_bucket_id" {
  description = "ID of the secure storage bucket"
  value       = module.secure_storage_bucket.bucket_id
}

output "logs_bucket_arn" {
  description = "ARN of the logs bucket"
  value       = module.application_logs_bucket.bucket_arn
}