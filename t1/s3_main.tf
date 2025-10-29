module "static_bucket" {
  source                 = "./s3"
  
  bucket_name             = var.smdcnature_bucket_name
  acl                     = "private"
  versioning              = "Disabled"
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
  // bucket_policy_data_src  = file("./templates/${var.smdcwebsite_bucket_policy}") //temp commented due to failed pipeline

  // enable_cloudtrail          = true #explicitly deny

  // cloudtrail_read_write_type = "WriteOnly"
  // cloudtrail_log_bucket      = module.smdcwebsite_log_bucket.s3_bucket_name
  // cloudtrail_log_prefix      = "cloudtrail/"
  // cloudtrail_kms_policy      = file("./templates/kms-cloudtrail-logging-policy-${var.env_name}.json")
  // cloudtrail_cloudwatch_log_grpup = "SMDCRevampCloudWatchLogGroupforCloudTrail-${var.env_name}"
  // cloudtrail_cloudwatch_role = var.smdcwebsite_bucket_cloudtrail_cw_log_group_role
}

resource "aws_s3_bucket_lifecycle_configuration" "assets_bucket_lifecycle" {
  bucket = module.static_bucket.s3_bucket_name

  rule {
    id     = "DeleteAfter10Years"
    status = "Enabled"

    filter {
      prefix = ""
    }
    expiration {
      days = 3650
    }
  }
}


// module "server_access_logs_bucket" {
//   source                 = "./s3"
  
//   bucket_name            = "staging.smdc.com-logging-server-access-logs" //"${var.smdcwebsite_bucket_name}-logging-server-access-logs"
//   acl                    = "log-delivery-write"
//   versioning             = "Disabled"
//   block_public_acls       = true
//   block_public_policy     = true
//   ignore_public_acls      = true
//   restrict_public_buckets = true
//   enable_retention        = true
//   retention_in_days       = 14
// }

// module "smdcwebsite_log_bucket" {
//   source                  = "./s3"
  
//   bucket_name             = "${var.smdcwebsite_bucket_name}-logging"
//   acl                     = "log-delivery-write"
//   versioning              = "Disabled"
//   block_public_acls       = true
//   block_public_policy     = true
//   ignore_public_acls      = true
//   restrict_public_buckets = true

//   log_enabled             = true
//   log_bucket              = module.server_access_logs_bucket.s3_bucket_name # server access logs of this bucket will be stored in the bukcet_logs created from the previous module "bucket_logs"
//   log_prefix              = "server_access_logs/"

//   bucket_policy_data_src  = file("./templates/s3-logging-bucket-${var.env_name}-policy.json")
//   enable_retention        = true
//   retention_in_days       = 14
// }

// module "smdcwebsite_alb_access_log_bucket" {
//   source                  = "./s3"
  
//   bucket_name             = var.alb_access_log_bucket
//   acl                     = "log-delivery-write"
//   versioning              = "Disabled"
//   block_public_acls       = true
//   block_public_policy     = true
//   ignore_public_acls      = true
//   restrict_public_buckets = true

//   bucket_policy_data_src  = file("./templates/s3-logging-bucket-${var.env_name}-alb-access-log-policy.json")
//   enable_retention        = true
//   retention_in_days       = 14
// }