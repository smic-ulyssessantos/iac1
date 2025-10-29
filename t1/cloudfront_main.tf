

# Data source to get the existing response headers policy
# data "aws_cloudfront_response_headers_policy" "smdc_website" {
#   name = "smdc-website"
# }

module "cdn" {
  source = "./cloudfront"

  alias_list = var.cf_alias_list
  comment   = "Cloudfront for SMDC Height ${var.env_name} Environment"

  waf_arn             = var.cf_waf_arn
  ipv6_enabled        = true
  price_class         = "PriceClass_All"

  create_origin_access_identity = true
  
  origin_access_identities = {
    s3_bucket = "CloudFront Access to SMDC nature Assets Bucket"
  }

  origin = {
    s3_origin_smdc = {
      domain_name = "staging.smdcnature.com.s3.ap-southeast-1.amazonaws.com"
      s3_origin_config = {
        origin_access_identity = "s3_bucket" // key in `origin_access_identities`
      }
    }

    alb_origin = {
      domain_name = module.alb.alb_dns # the domain name of either the S3 bucket, or website of your custom origin. You can put ALB DNS. Refer to the ALB template readme file for reference
      
      custom_origin_config = {
        http_port              = 80
        https_port             = 443
        origin_protocol_policy = "https-only" # Allowed values: http-only, https-only, match-viewer
        origin_ssl_protocols   = ["TLSv1.2"] # A list of one or more of SSLv3, TLSv1, TLSv1.1, and TLSv1.2
        origin_keepalive_timeout = 5 # the custom KeepAlive timeout, in seconds
      }
      custom_header = [
        {
          name  = "smdcweb-xx"
          value = data.aws_ssm_parameter.secret_header.value
        }
      ]
    }
  }

  default_cache_behavior = {
    target_origin_id       = "alb_origin" //specify the key name of the origin defined on origin block to associate this cache behavior to specific origin
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD", "OPTIONS", "PUT", "POST", "PATCH", "DELETE"]
    cached_methods         = ["GET", "HEAD", "OPTIONS"]
    compress               = true
    query_string           = true
    use_forwarded_values   = true
    headers                = ["Host"]
    cookies_forward        = "all"

    min_ttl                = 0
    default_ttl            = 86400
    max_ttl                = 31536000

  }

  ordered_cache_behavior = [
    {
      path_pattern           = "/app/uploads/*"
      target_origin_id       = "s3_origin_smdc"
      viewer_protocol_policy = "redirect-to-https"
      allowed_methods        = ["GET", "HEAD", "OPTIONS"]
      cached_methods         = ["GET", "HEAD"]
      compress               = true
      query_string           = true

      forwarded_values = {
        query_string = true
        cookies = {
          forward = "all"
        }
      }

      min_ttl                = 0
      default_ttl            = 86400
      max_ttl                = 31536000
    }
  ]
  
  viewer_certificate = {
    acm_certificate_arn       = module.acm_cloudfront.acm_arn
    ssl_support_method        = "sni-only"
    minimum_protocol_version  = "TLSv1.2_2021"
    cloudfront_default_certificate = false // Set to true if you want viewers to use HTTPS to request your objects and you're using the CloudFront domain name for your distribution
  }
depends_on = [ module.acm_cloudfront, module.acm_regional ]
}// end of smdc CF
