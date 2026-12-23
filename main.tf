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

# Read-only check: who am I and where am I?
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

output "connected_region" {
  value = data.aws_region.current.region
}

output "connected_role" {
  value = element(split("/", data.aws_caller_identity.current.arn), 1)
}