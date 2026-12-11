terraform {
  required_version = "= 1.17.1"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "= 6.25.0"
    }
  }
}
variable "account_id" {
  type = string
}
variable "allow_bucket_purge" {
  type    = bool
  default = false
}
variable "enable_budget" {
  type    = bool
  default = false
}
variable "budget_email" {
  type    = string
  default = ""
}
provider "aws" {
  region              = "ap-southeast-2"
  allowed_account_ids = [var.account_id]
  default_tags {
    tags = {
      Project = "shoeshop"
      Managed = "terraform"
    }
  }
}
resource "aws_s3_bucket" "lab" {
  for_each      = toset(["tfstate", "backups"])
  bucket        = "shoeshop-${var.account_id}-ap-southeast-2-${each.key}"
  force_destroy = var.allow_bucket_purge
}
resource "aws_s3_bucket_public_access_block" "lab" {
  for_each                = aws_s3_bucket.lab
  bucket                  = each.value.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
resource "aws_s3_bucket_server_side_encryption_configuration" "lab" {
  for_each = aws_s3_bucket.lab
  bucket   = each.value.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
resource "aws_s3_bucket_versioning" "state" {
  bucket = aws_s3_bucket.lab["tfstate"].id
  versioning_configuration {
    status = "Enabled"
  }
}
resource "aws_s3_bucket_lifecycle_configuration" "backups" {
  bucket = aws_s3_bucket.lab["backups"].id
  rule {
    id     = "expire-lab-backups"
    status = "Enabled"
    filter {
      prefix = "backups/shoeshop/"
    }
    expiration {
      days = 14
    }
    abort_incomplete_multipart_upload {
      days_after_initiation = 1
    }
  }
}
resource "aws_budgets_budget" "lab" {
  count        = var.enable_budget ? 1 : 0
  name         = "shoeshop-account-budget"
  budget_type  = "COST"
  limit_amount = "100"
  limit_unit   = "USD"
  time_unit    = "MONTHLY"
  cost_types {
    include_credit = false
    include_refund = false
  }
  dynamic "notification" {
    for_each = toset([20, 50, 80, 100])
    content {
      comparison_operator        = "GREATER_THAN"
      threshold                  = notification.value
      threshold_type             = "ABSOLUTE_VALUE"
      notification_type          = "ACTUAL"
      subscriber_email_addresses = [var.budget_email]
    }
  }
  lifecycle {
    precondition {
      condition     = can(regex("^[^@]+@[^@]+[.][^@]+$", var.budget_email))
      error_message = "Set a real budget_email before enabling the budget."
    }
  }
}
output "state_bucket" {
  value = aws_s3_bucket.lab["tfstate"].id
}
output "backup_bucket" {
  value = aws_s3_bucket.lab["backups"].id
}
