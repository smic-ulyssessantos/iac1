######################
#  CloudFront
######################

variable "alias_list" {
  description = "Extra CNAMEs (alternate domain names), if any, for this distribution."
  type        = list(string)
  default     = [] 
}

variable "comment" {
  description = "Any comments you want to include about the distribution."
  type        = string
  default  = null  
}

variable "default_root_object" {
  type        = string
  default  = null  
}

variable "waf_arn" {
  description = <<EOF
    If you're using AWS WAF to filter CloudFront requests, the ARN of the AWS WAF web ACL that is associated with the distribution.
    The WAF Web ACL must exist in the WAF Global (CloudFront) region and the credentials configuring this argument must have
    waf:GetWebACL permissions assigned. If using WAFv2, provide the ARN of the web ACL.
  EOF
  type        = string
  default     = null
}

variable "ipv6_enabled" {
  description = "Whether the IPv6 is enabled for the distribution."
  type = bool
  default = true
}

variable "price_class" {
  description = "The price class for this distribution. One of `PriceClass_All`, `PriceClass_200`, `PriceClass_100`"
  type = string
  default = "PriceClass_All"
}

variable "create_origin_access_identity" {
  description = "Controls if CloudFront origin access identity should be created"
  type        = bool
  default     = false
}

variable "origin_access_identities" {
  description = "Map of CloudFront origin access identities (value as a comment)"
  type        = map(string)
  default     = {}
}

variable "origin" {
  description = "One or more origins for this distribution (multiples allowed)."
  type = any
  default = null
}

variable "origin_group" {
  description = "One or more origin_group for this distribution (multiples allowed)." 
  type        = any
  default     = {}
}

variable "logging_config" {
  description = "The logging configuration that controls how logs are written to your distribution (maximum one)." 
  type        = any
  default     = {}
}

variable "default_cache_behavior" {
  description = "The default cache behavior for this distribution" 
  type        = any
  default     = null
}

variable "ordered_cache_behavior" {
  description = <<EOF
    An ordered list of cache behaviors resource for this distribution. List from top to bottom in order of precedence.
    The topmost cache behavior will have precedence 0.
  EOF
  type        = any
  default     = []
}

variable "viewer_certificate" {
  description = "The SSL configuration for this distribution" 
  type        = any
  default     = {
      "cloudfront_default_certificate": true,
      "minimum_protocol_version": "TLSv1.2_2021"
    }
}

variable "geo_restriction" {
  description = "The restriction configuration for this distribution (geo_restrictions)"
  type        = any
  default     = {} 
}

variable "custom_error_response" {
  description = "One or more custom error response elements"
  type        = any
  default     = {}
}