# S3 Table Bucket Example

Example for S3 table buckets optimized for analytics workloads and data lake formats.

## Features

- Table buckets for analytics workloads
- Apache Iceberg format support
- Delta Lake format support
- AES256 and KMS encryption
- Single AZ deployment for performance

## Usage

### Basic Table Bucket
```bash
terraform init
terraform plan
terraform apply
```

### Custom Configuration
```hcl
environment        = "dev"
availability_zone_id = "us-west-2a"
kms_key_id         = "arn:aws:kms:us-west-2:123456789012:key/12345678-1234-1234-1234-123456789012"
```

## Requirements

- Terraform >= 1.6.0
- AWS Provider >= 6.10

## Key Variables

| Variable | Description | Default |
|----------|-------------|----------|
| `environment` | Environment name | `"production"` |
| `availability_zone_id` | AZ for table bucket | `"ap-south-1a"` |
| `kms_key_id` | KMS key for encryption | `null` |

## Outputs

- `analytics_table_bucket_name` - Name of analytics table bucket
- `analytics_table_bucket_arn` - ARN of analytics table bucket
- `delta_table_bucket_name` - Name of Delta Lake table bucket
- `delta_table_bucket_arn` - ARN of Delta Lake table bucket