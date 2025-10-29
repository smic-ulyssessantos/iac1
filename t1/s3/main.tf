#################
#  S3
#################

resource "aws_s3_bucket" "bucket" {
  bucket          = var.bucket_name
  force_destroy   = true
}

#--- block public access ---#
resource "aws_s3_bucket_public_access_block" "acl_bucket" {
  bucket                    = var.bucket_name
  block_public_acls         = var.block_public_acls
  block_public_policy       = var.block_public_policy
  ignore_public_acls        = var.ignore_public_acls
  restrict_public_buckets   = var.restrict_public_buckets
}

resource "aws_s3_bucket_policy" "iam_policy" {
  count  = ((var.bucket_policy_data_src == "") || (var.bucket_policy_data_src == null)) ? 0 : 1

  bucket = aws_s3_bucket.bucket.id
  policy = var.bucket_policy_data_src

  depends_on = [
    aws_s3_bucket_public_access_block.acl_bucket
  ]
}

# Encyrption
resource "aws_s3_bucket_server_side_encryption_configuration" "encryption" {
  bucket = aws_s3_bucket.bucket.bucket

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Versioning
resource "aws_s3_bucket_versioning" "versioning" {
  bucket = aws_s3_bucket.bucket.id
  versioning_configuration {
    status = var.versioning
  }
}

# ACL
resource "aws_s3_bucket_acl" "acl" {
  bucket = aws_s3_bucket.bucket.id
  acl    = var.acl
  depends_on = [aws_s3_bucket_ownership_controls.s3_bucket_acl_ownership]
}

# Resource to avoid error "AccessControlListNotSupported: The bucket does not allow ACLs"
resource "aws_s3_bucket_ownership_controls" "s3_bucket_acl_ownership" {
  bucket = aws_s3_bucket.bucket.id
  rule {
    object_ownership = "ObjectWriter"
  }
}

# Server Access Logging
resource "aws_s3_bucket_logging" "logging" {
  count = var.log_enabled == true ? 1 : 0

  bucket = aws_s3_bucket.bucket.id

  target_bucket = var.log_bucket
  target_prefix = var.log_prefix
}

# Lifecycle Policy

resource "aws_s3_bucket_lifecycle_configuration" "s3" {
  count = var.enable_retention == true ? 1 : 0

  bucket = aws_s3_bucket.bucket.id

  rule {
    id     = "retention-rule"
    status = "Enabled"
    filter {
      prefix = ""
    }
    expiration {
      days = var.retention_in_days
    }
  }
}

# Data Logging Events
data "aws_s3_bucket" "bucket" {
  bucket = aws_s3_bucket.bucket.id
}

resource "aws_cloudwatch_log_group" "cloudtrail_bucket_cw_log_group" {
  count = var.enable_cloudtrail == true ? 1 : 0
  name  = var.cloudtrail_cloudwatch_log_grpup
}

resource "aws_kms_key" "cloudtrail_bucket_kms_key" {
  count = var.enable_cloudtrail == true ? 1 : 0
  
  description         = "KMS key for cloudtrail-${var.bucket_name}"
  policy              = var.cloudtrail_kms_policy
  enable_key_rotation = true
}

resource "aws_cloudtrail" "cloudtrail_bucket" {
  count = var.enable_cloudtrail == true ? 1 : 0

  name                          = "cloudtrail-${var.bucket_name}"
  s3_bucket_name                = var.cloudtrail_log_bucket
  s3_key_prefix                 = var.cloudtrail_log_prefix
  include_global_service_events = false
  enable_log_file_validation    = true
  kms_key_id                    = aws_kms_key.cloudtrail_bucket_kms_key[0].arn
  cloud_watch_logs_group_arn    = "${aws_cloudwatch_log_group.cloudtrail_bucket_cw_log_group[0].arn}:*"
  cloud_watch_logs_role_arn     = var.cloudtrail_cloudwatch_role

  event_selector {
    read_write_type           = var.cloudtrail_read_write_type
    include_management_events = true

    data_resource {
      type = "AWS::S3::Object"

      # Make sure to append a trailing '/' to your ARN if you want
      # to monitor all objects in a bucket.
      values = ["${data.aws_s3_bucket.bucket.arn}/"]
    }
  }
}