terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Region comes from your AWS CLI settings
provider "aws" {}

# Target bucket. We will misconfigure it later to test remediation.
resource "aws_s3_bucket" "target" {
  bucket_prefix = "auto-remediation-target-"

  tags = {
    Project = "cloud-auto-remediation"
  }
}

# Secure baseline: block every form of public access
resource "aws_s3_bucket_public_access_block" "target" {
  bucket = aws_s3_bucket.target.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

output "bucket_name" {
  value = aws_s3_bucket.target.bucket
}