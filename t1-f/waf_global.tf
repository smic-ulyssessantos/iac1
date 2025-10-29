provider "aws" {
  alias  = "waf"
  region = "us-east-1"
}

resource "aws_wafv2_ip_set" "allowed_ips" {
  name               = "IPWhitelist-nature"
  description        = "Allowed IP set"
  scope              = "CLOUDFRONT"
  provider           = aws.waf
  ip_address_version = "IPV4"
  addresses          = var.waf_ip_whitelisting_list
}

resource "aws_wafv2_ip_set" "blocked_ips" {
  name               = "blocklist-ip-nature"
  description        = "ITSS CSOC Blocklist"
  scope              = "CLOUDFRONT"
  provider           = aws.waf
  ip_address_version = "IPV4"
  addresses          = []

  lifecycle {
    ignore_changes = [
      addresses
    ]
  }
}

resource "aws_wafv2_web_acl" "waf_global" {
  name  = "${var.project_alias}-global-${var.env_name}-waf"
  scope = "CLOUDFRONT"
  provider = aws.waf

  default_action {
    block {}
  }

  rule {
    name     = "block-ip"
    priority = 0
    action {
      block {}
    }
    statement {
      ip_set_reference_statement {
        arn = resource.aws_wafv2_ip_set.blocked_ips.arn
      }
    }
    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "block-ip"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "rate-limit"
    priority = 1
    action {
      block {}
    }
    statement {
      rate_based_statement {
        limit              = 500
        aggregate_key_type = "IP"
      }
    }
    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "rate-limit"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name = "AWS-AWSManagedRulesAmazonIpReputationList"
    priority = 2
    override_action {
      none {}
    }
    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesAmazonIpReputationList"
        vendor_name = "AWS"
      }
    }
    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "AWS-AWSManagedRulesAmazonIpReputationList"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name = "AWS-AWSManagedRulesAnonymousIpList"
    priority = 3
    override_action {
      none {}
    }
    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesAnonymousIpList"
        vendor_name = "AWS"

        rule_action_override {
          name = "AnonymousIPList"
          action_to_use {
            count {}
          }
        }

        rule_action_override {
          name = "HostingProviderIPList"
          action_to_use {
            count {}
          }
        }
      }
    }
    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "AWS-AWSManagedRulesAnonymousIpList"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "AWS-AWSManagedRulesCommonRuleSet"
    priority = 4
    override_action {
      none {}
    }
    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesCommonRuleSet"
        vendor_name = "AWS"
        
        rule_action_override {
          action_to_use {
            count {}
          }
          name = "SizeRestrictions_BODY"
        }
        rule_action_override {
          action_to_use {
            count {}
          }
          name = "CrossSiteScripting_BODY"
        }
        rule_action_override {
          action_to_use {
            count {}
          }
          name = "NoUserAgent_HEADER"
        }

      }
    }
    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "AWS-AWSManagedRulesCommonRuleSet"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "AWS-AWSManagedRulesKnownBadInputsRuleSet"
    priority = 5
    override_action {
      none {}
    }
    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesKnownBadInputsRuleSet"
        vendor_name = "AWS"
      }
    }
    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "AWS-AWSManagedRulesKnownBadInputsRuleSet"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "AWS-AWSManagedRulesLinuxRuleSet"
    priority = 6
    override_action {
      none {}
    }
    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesLinuxRuleSet"
        vendor_name = "AWS"
      }
    }
    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "AWS-AWSManagedRulesLinuxRuleSet"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "AWS-AWSManagedRulesSQLiRuleSet"
    priority = 7
    override_action {
      none {}
    }
    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesSQLiRuleSet"
        vendor_name = "AWS"
      }
    }
    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "AWS-AWSManagedRulesSQLiRuleSet"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "AWS-AWSManagedRulesPHPRuleSet"
    priority = 8
    override_action {
      none {}
    }
    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesPHPRuleSet"
        vendor_name = "AWS"
      }
    }
    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "AWS-AWSManagedRulesPHPRuleSet"
      sampled_requests_enabled   = true
    }
  }

  //Custom Rule for SizeRestrictions_BODY
  rule {
    name     = "Custom-Block-SizeRestrictions_BODY"
    priority = 9
    action {
      block {}
    }
    statement {
      and_statement {
        statement {
          label_match_statement {
            key   = "awswaf:managed:aws:core-rule-set:SizeRestrictions_BODY"
            scope = "LABEL"
          }
        }
        statement {
          not_statement {
            statement {
              or_statement {

                statement {
                  byte_match_statement {
                    positional_constraint = "CONTAINS"
                    search_string         = "/pop-portal/*"
                    field_to_match {
                      uri_path {}
                    }
                    text_transformation {
                      priority = 0
                      type     = "NONE"
                    }
                  }
                }
                statement {
                  byte_match_statement {
                    positional_constraint = "ENDS_WITH"
                    search_string         = "/careers/*"
                    field_to_match {
                      uri_path {}
                    }
                    text_transformation {
                      priority = 1
                      type     = "NONE"
                    }
                  }
                }
                statement {
                  byte_match_statement {
                    positional_constraint = "STARTS_WITH"
                    search_string         = "/get-a-quote/*"
                    field_to_match {
                      uri_path {}
                    }
                    text_transformation {
                      priority = 2
                      type     = "NONE"
                    }
                  }
                }
                statement {
                  byte_match_statement {
                    positional_constraint = "STARTS_WITH"
                    search_string         = "/contact/*"
                    field_to_match {
                      uri_path {}
                    }
                    text_transformation {
                      priority = 2
                      type     = "NONE"
                    }
                  }
                }
                statement {
                  byte_match_statement {
                    positional_constraint = "STARTS_WITH"
                    search_string         = "/home-buyers-guide/*"
                    field_to_match {
                      uri_path {}
                    }
                    text_transformation {
                      priority = 2
                      type     = "NONE"
                    }
                  }
                }
                statement {
                  byte_match_statement {
                    positional_constraint = "STARTS_WITH"
                    search_string         = "/content/uploads/*"
                    field_to_match {
                      uri_path {}
                    }
                    text_transformation {
                      priority = 2
                      type     = "NONE"
                    }
                  }
                }
                statement {
                  byte_match_statement {
                    positional_constraint = "STARTS_WITH"
                    search_string         = "/app/uploads/*"
                    field_to_match {
                      uri_path {}
                    }
                    text_transformation {
                      priority = 2
                      type     = "NONE"
                    }
                  }
                }

              }//end of or_statement
            }
          }//end of not_statement

        }
      }//end of and_statement
    }
    visibility_config {
      cloudwatch_metrics_enabled = false
      metric_name                = "Custom-Block-SizeRestrictions_BODY-metric"
      sampled_requests_enabled   = true
    }
  }

  //Custom Rule for CrossSiteScripting_BODY
  rule {
    name     = "Custom-Block-CrossSiteScripting_BODY"
    priority = 10
    action {
      block {}
    }
    statement {
      and_statement {
        statement {
          label_match_statement {
            key   = "awswaf:managed:aws:core-rule-set:CrossSiteScripting_BODY"
            scope = "LABEL"
          }
        }
        statement {
          not_statement {
            statement {
              or_statement {

                statement {
                  byte_match_statement {
                    positional_constraint = "CONTAINS"
                    search_string         = "/pop-portal/*"
                    field_to_match {
                      uri_path {}
                    }
                    text_transformation {
                      priority = 0
                      type     = "NONE"
                    }
                  }
                }
                statement {
                  byte_match_statement {
                    positional_constraint = "ENDS_WITH"
                    search_string         = "/careers/*"
                    field_to_match {
                      uri_path {}
                    }
                    text_transformation {
                      priority = 1
                      type     = "NONE"
                    }
                  }
                }
                statement {
                  byte_match_statement {
                    positional_constraint = "STARTS_WITH"
                    search_string         = "/get-a-quote/*"
                    field_to_match {
                      uri_path {}
                    }
                    text_transformation {
                      priority = 2
                      type     = "NONE"
                    }
                  }
                }
                statement {
                  byte_match_statement {
                    positional_constraint = "STARTS_WITH"
                    search_string         = "/contact/*"
                    field_to_match {
                      uri_path {}
                    }
                    text_transformation {
                      priority = 2
                      type     = "NONE"
                    }
                  }
                }
                statement {
                  byte_match_statement {
                    positional_constraint = "STARTS_WITH"
                    search_string         = "/home-buyers-guide/*"
                    field_to_match {
                      uri_path {}
                    }
                    text_transformation {
                      priority = 2
                      type     = "NONE"
                    }
                  }
                }
                statement {
                  byte_match_statement {
                    positional_constraint = "STARTS_WITH"
                    search_string         = "/content/uploads/*"
                    field_to_match {
                      uri_path {}
                    }
                    text_transformation {
                      priority = 2
                      type     = "NONE"
                    }
                  }
                }
                statement {
                  byte_match_statement {
                    positional_constraint = "STARTS_WITH"
                    search_string         = "/app/uploads/*"
                    field_to_match {
                      uri_path {}
                    }
                    text_transformation {
                      priority = 2
                      type     = "NONE"
                    }
                  }
                }

              }//end of or_statement
            }
          }//end of not_statement

        }
      }//end of and_statement
    }
    visibility_config {
      cloudwatch_metrics_enabled = false
      metric_name                = "Custom-Block-CrossSiteScripting_BODY-metric"
      sampled_requests_enabled   = true
    }
  }

  //Custom Rule for NoUserAgent_HEADER
  rule {
    name     = "Custom-Block-NoUserAgent_HEADER"
    priority = 11
    action {
      block {}
    }
    statement {
      and_statement {
        statement {
          label_match_statement {
            key   = "awswaf:managed:aws:core-rule-set:NoUserAgent_HEADER"
            scope = "LABEL"
          }
        }
        statement {
          not_statement {
            statement {
              or_statement {

                statement {
                  byte_match_statement {
                    positional_constraint = "CONTAINS"
                    search_string         = "/pop-portal/*"
                    field_to_match {
                      uri_path {}
                    }
                    text_transformation {
                      priority = 0
                      type     = "NONE"
                    }
                  }
                }
                statement {
                  byte_match_statement {
                    positional_constraint = "ENDS_WITH"
                    search_string         = "/careers/*"
                    field_to_match {
                      uri_path {}
                    }
                    text_transformation {
                      priority = 1
                      type     = "NONE"
                    }
                  }
                }
                statement {
                  byte_match_statement {
                    positional_constraint = "STARTS_WITH"
                    search_string         = "/get-a-quote/*"
                    field_to_match {
                      uri_path {}
                    }
                    text_transformation {
                      priority = 2
                      type     = "NONE"
                    }
                  }
                }
                statement {
                  byte_match_statement {
                    positional_constraint = "STARTS_WITH"
                    search_string         = "/contact/*"
                    field_to_match {
                      uri_path {}
                    }
                    text_transformation {
                      priority = 2
                      type     = "NONE"
                    }
                  }
                }
                statement {
                  byte_match_statement {
                    positional_constraint = "STARTS_WITH"
                    search_string         = "/home-buyers-guide/*"
                    field_to_match {
                      uri_path {}
                    }
                    text_transformation {
                      priority = 2
                      type     = "NONE"
                    }
                  }
                }
                statement {
                  byte_match_statement {
                    positional_constraint = "STARTS_WITH"
                    search_string         = "/content/uploads/*"
                    field_to_match {
                      uri_path {}
                    }
                    text_transformation {
                      priority = 2
                      type     = "NONE"
                    }
                  }
                }
                statement {
                  byte_match_statement {
                    positional_constraint = "STARTS_WITH"
                    search_string         = "/app/uploads/*"
                    field_to_match {
                      uri_path {}
                    }
                    text_transformation {
                      priority = 2
                      type     = "NONE"
                    }
                  }
                }

              }//end of or_statement
            }
          }//end of not_statement

        }
      }//end of and_statement
    }
    visibility_config {
      cloudwatch_metrics_enabled = false
      metric_name                = "Custom-Block-NoUserAgent_HEADER-metric"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "allow-whitelist"
    priority = 12
    action {
      allow {}
    }
    statement {
      ip_set_reference_statement {
        arn = resource.aws_wafv2_ip_set.allowed_ips.arn
      }
    }
    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "allow-whitelist"
      sampled_requests_enabled   = true
    }
  }
  
  
  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "${var.project_alias}-global-${var.env_name}-waf-metric"
    sampled_requests_enabled   = true
  }
}

resource "aws_wafv2_web_acl_logging_configuration" "waf_global_logging" {
  count = var.waf_logging_enabled == true ? 1 : 0
  provider                = aws.waf
  log_destination_configs = [module.waf_logs_bucket[0].s3_bucket_arn] //[module.bucket_waf_logs[0].s3_bucket_arn]
  resource_arn            = aws_wafv2_web_acl.waf_global.arn
}