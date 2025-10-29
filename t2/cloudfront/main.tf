######################
#  CloudFront
######################

module "cloudfront" {
  source = "github.com/terraform-aws-modules/terraform-aws-cloudfront.git?ref=288e836"

  # Basic Settings
  aliases             = var.alias_list
  comment             = var.comment
  default_root_object = var.default_root_object
  web_acl_id          = var.waf_arn
  enabled             = true
  retain_on_delete    = false
  wait_for_deployment = true

  # Feature Flags
  create_monitoring_subscription = false
  is_ipv6_enabled                = var.ipv6_enabled
  price_class                    = var.price_class

  # Origin Configuration
  create_origin_access_identity = var.create_origin_access_identity
  origin_access_identities      = var.origin_access_identities
  origin                        = var.origin
  origin_group                  = var.origin_group

  # Behavior and Security
  logging_config         = var.logging_config
  default_cache_behavior = var.default_cache_behavior
  ordered_cache_behavior = var.ordered_cache_behavior
  viewer_certificate     = var.viewer_certificate
  geo_restriction        = var.geo_restriction
  custom_error_response  = var.custom_error_response

  tags = var.tags
}