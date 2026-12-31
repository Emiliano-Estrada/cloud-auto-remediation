output "ingestion_bucket_name" {
  description = "Name of the S3 ingestion bucket"
  value       = aws_s3_bucket.ingestion.id
}

output "ingestion_bucket_arn" {
  description = "ARN of the S3 ingestion bucket"
  value       = aws_s3_bucket.ingestion.arn
}

output "kms_key_arn" {
  description = "KMS key ARN used for encryption (null if using AWS-managed aws/s3 key)"
  value       = var.use_customer_managed_kms ? aws_kms_key.ingestion_key[0].arn : "alias/aws/s3 (AWS-managed, no dedicated ARN)"
}

output "encryption_mode" {
  description = "Which KMS mode is active"
  value       = var.use_customer_managed_kms ? "customer-managed-kms (~$1/mo)" : "aws-managed-kms (free)"
}