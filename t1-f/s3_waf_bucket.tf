module "waf_logs_bucket" {
  count = var.waf_logging_enabled == true ? 1 : 0
  source                 = "./s3"
  bucket_name            = "aws-waf-logs-${var.project_alias}-${var.env_name}"
  enable_acl             = false
  acl                    = "bucket-owner-full-control"
  bucket_ownership       = "BucketOwnerEnforced"
  versioning             = "Disabled"
  enable_retention       = true
  retention_in_days      = 2
  bucket_policy_data_src = file("./templates/s3-waf-log-bucket-${var.env_name}-policy.json")
  enable_graylog         = var.waf_logging_enable_graylog
  graylog_queue_arn      = var.waf_logging_graylog_sqs_arn
}