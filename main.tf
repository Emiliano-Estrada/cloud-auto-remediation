terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.0"
    }
  }
}

# Region comes from your AWS CLI settings
provider "aws" {}

variable "alert_email" {
  description = "Where remediation alerts are sent"
  type        = string
}

# --- Target bucket ---
resource "aws_s3_bucket" "target" {
  bucket_prefix = "auto-remediation-target-"

  tags = {
    Project = "cloud-auto-remediation"
  }
}

resource "aws_s3_bucket_public_access_block" "target" {
  bucket = aws_s3_bucket.target.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# --- Alerts ---
resource "aws_sns_topic" "alerts" {
  name = "cloud-auto-remediation-alerts"
}

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

# --- Permissions: only what the function needs ---
resource "aws_iam_role" "lambda" {
  name = "cloud-auto-remediation-lambda"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "logs" {
  role       = aws_iam_role.lambda.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy" "remediation" {
  name = "remediation"
  role = aws_iam_role.lambda.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "s3:ListAllMyBuckets"
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetBucketPublicAccessBlock",
          "s3:PutBucketPublicAccessBlock"
        ]
        Resource = "arn:aws:s3:::auto-remediation-target-*"
      },
      {
        Effect   = "Allow"
        Action   = "sns:Publish"
        Resource = aws_sns_topic.alerts.arn
      }
    ]
  })
}

# --- Function ---
data "archive_file" "function" {
  type        = "zip"
  output_path = "${path.module}/build/function.zip"

  source {
    filename = "lambda_function.py"
    content  = file("${path.module}/lambda_function.py")
  }
  source {
    filename = "detect.py"
    content  = file("${path.module}/detect.py")
  }
  source {
    filename = "remediate.py"
    content  = file("${path.module}/remediate.py")
  }
}

resource "aws_lambda_function" "remediation" {
  function_name    = "cloud-auto-remediation"
  role             = aws_iam_role.lambda.arn
  runtime          = "python3.13"
  handler          = "lambda_function.lambda_handler"
  filename         = data.archive_file.function.output_path
  source_code_hash = data.archive_file.function.output_base64sha256
  timeout          = 30

  environment {
    variables = {
      TOPIC_ARN = aws_sns_topic.alerts.arn
    }
  }
}

output "bucket_name" {
  value = aws_s3_bucket.target.bucket
}