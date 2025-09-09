# Complete S3 Bucket Example

Example showing multiple S3 bucket configurations with security and performance features.

## Features

- Secure storage bucket with versioning
- Application logs bucket with lifecycle
- Analytics directory bucket
- Encryption and access policies
- ELB/ALB log delivery support

## Usage

### Deploy All Buckets
```bash
terraform init
terraform plan
terraform apply
```

### Customize Environment
```hcl
environment  = "staging"
project_name = "my-app"
```

## Requirements

- Terraform >= 1.6.0
- AWS Provider >= 6.10

## Key Variables

| Variable | Description | Default |
|----------|-------------|----------|
| `environment` | Environment name | `"production"` |
| `project_name` | Project name for resources | `"my-project"` |

## Outputs

- `secure_bucket_id` - ID of the secure storage bucket
- `logs_bucket_arn` - ARN of the logs bucket