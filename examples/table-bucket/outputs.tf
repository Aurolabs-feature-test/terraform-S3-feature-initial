output "analytics_table_bucket_name" {
  description = "Name of the analytics table bucket"
  value       = module.analytics_table_bucket.table_bucket_name
}

output "analytics_table_bucket_arn" {
  description = "ARN of the analytics table bucket"
  value       = module.analytics_table_bucket.table_bucket_arn
}

output "delta_table_bucket_name" {
  description = "Name of the Delta Lake table bucket"
  value       = module.delta_table_bucket.table_bucket_name
}

output "delta_table_bucket_arn" {
  description = "ARN of the Delta Lake table bucket"
  value       = module.delta_table_bucket.table_bucket_arn
}