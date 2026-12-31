variable "aws_region" {
  description = "AWS region for the ingestion layer"
  type        = string
  default     = "us-east-2"
}

variable "project_name" {
  description = "Project prefix used in resource naming"
  type        = string
  default     = "secure-ingestion"
}

variable "environment" {
  description = "Deployment environment (dev/staging/prod)"
  type        = string
  default     = "dev"
}

variable "use_customer_managed_kms" {
  description = "If true, creates a customer-managed KMS key ($1/mo). If false, uses free AWS-managed aws/s3 key."
  type        = bool
  default     = false
}

variable "allowed_principal_arns" {
  description = "IAM role/user ARNs explicitly allowed to write to the ingestion bucket (least privilege)"
  type        = list(string)
  default     = []
}

variable "noncurrent_version_expiration_days" {
  description = "Days to retain noncurrent (old) object versions before expiry, to control storage cost"
  type        = number
  default     = 30
}