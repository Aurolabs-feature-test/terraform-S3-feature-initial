# S3 Bucket Terraform Module

Terraform module for AWS S3 buckets with security and performance features.

## Features

- Standard, Directory, and Table buckets
- Encryption (SSE-S3, SSE-KMS)
- Versioning and lifecycle management
- CORS configuration
- Access logging and policies
- Public access blocking

## Usage

### Basic Bucket
```hcl
module "s3_bucket" {
  source = "./terraform-S3"

  bucket_name = "my-bucket"
  
  resource_tags = {
    Environment = "production"
  }
}
```

### Table Bucket (Analytics)
```hcl
module "table_bucket" {
  source = "./terraform-S3"

  bucket_name          = "analytics-data"
  is_table_bucket      = true
  availability_zone_id = "ap-south-1a"
}
```



## Examples

See `examples/` folder for complete configurations:
- `examples/complete/` - Multiple bucket types
- `examples/table-bucket/` - Analytics workloads

## Requirements

- Terraform >= 1.6.0
- AWS Provider >= 6.10

## Key Variables

| Variable | Description | Default |
|----------|-------------|----------|
| `bucket_name` | S3 bucket name | `null` |
| `is_table_bucket` | Create table bucket | `false` |
| `is_directory_bucket` | Create directory bucket | `false` |
| `encryption_configuration` | Encryption settings | `{}` |
| `resource_tags` | Bucket tags | `{}` |

## Outputs

- `bucket_id` - Bucket identifier
- `bucket_arn` - Bucket ARN
- `table_bucket_name` - Table bucket name (if created)
- `directory_bucket_name` - Directory bucket name (if created)