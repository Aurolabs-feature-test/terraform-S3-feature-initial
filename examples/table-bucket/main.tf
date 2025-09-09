# S3 Table Bucket for Analytics Workloads
# Optimized for Apache Iceberg, Delta Lake, and Hudi

module "analytics_table_bucket" {
  source = "../../"

  bucket_name     = "analytics-table-${var.environment}"
  is_table_bucket = true
  
  availability_zone_id = var.availability_zone_id
  
  encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
    }
  }

  resource_tags = {
    Environment = var.environment
    Project     = "data-analytics"
    Purpose     = "table-storage"
    Format      = "iceberg"
  }
}

# Table bucket for Delta Lake format
module "delta_table_bucket" {
  source = "../../"

  bucket_name     = "delta-lake-${var.environment}"
  is_table_bucket = true
  
  availability_zone_id = var.availability_zone_id
  
  encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm     = "aws:kms"
        kms_master_key_id = var.kms_key_id
      }
    }
  }

  resource_tags = {
    Environment = var.environment
    Project     = "data-lake"
    Purpose     = "delta-tables"
    Format      = "delta"
  }
}