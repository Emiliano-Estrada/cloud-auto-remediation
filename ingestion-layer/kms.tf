resource "aws_kms_key" "ingestion_key" {
  count                   = var.use_customer_managed_kms ? 1 : 0
  description             = "CMK for ${var.project_name} ingestion bucket encryption"
  deletion_window_in_days = 30
  enable_key_rotation     = true

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "EnableRootAccountFullAccess"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "AllowS3ServiceUse"
        Effect = "Allow"
        Principal = {
          Service = "s3.amazonaws.com"
        }
        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey*"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "aws:SourceAccount" = data.aws_caller_identity.current.account_id
          }
        }
      },
      {
        Sid    = "AllowCloudTrailEncrypt"
        Effect = "Allow"
        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }
        Action = [
          "kms:GenerateDataKey*",
          "kms:DescribeKey"
        ]
        Resource = "*"
      }
    ]
  })

  tags = {
    Project     = var.project_name
    Environment = var.environment
    Layer       = "ingestion"
  }
}

resource "aws_kms_alias" "ingestion_key_alias" {
  count         = var.use_customer_managed_kms ? 1 : 0
  name          = "alias/${var.project_name}-ingestion"
  target_key_id = aws_kms_key.ingestion_key[0].key_id
}

data "aws_caller_identity" "current" {}

locals {
  kms_key_id = var.use_customer_managed_kms ? aws_kms_key.ingestion_key[0].arn : "alias/aws/s3"
}