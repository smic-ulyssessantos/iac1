##################
#      ALB
##################

module "app_lb" {
  source                  = "github.com/terraform-aws-modules/terraform-aws-alb.git?ref=596cc0f"
  name                    = "${var.alb_name}"
  
  load_balancer_type         = "application"
  internal                   = var.alb_internal
  
  drop_invalid_header_fields = false
  enable_deletion_protection = true
  enable_http2               = true
  enable_waf_fail_open       = false
  idle_timeout               = 60
  ip_address_type            = "ipv4"
  
  vpc_id                  = var.vpc_id
  security_groups         = var.security_group_list
  subnets                 = data.aws_subnets.subnet_list.ids
  
  # access_logs = var.access_logs_enabled == false ? {} : {
  #   bucket                = var.access_logs_bucket_name
  #   enabled               = var.access_logs_enabled
  #   prefix                = var.access_logs_prefix
  # }
  
  http_tcp_listeners      = var.http_tcp_listeners
  http_tcp_listener_rules = var.http_tcp_listener_rules
  
  https_listeners         = var.https_listeners
  https_listener_rules    = var.https_listener_rules
  
  target_groups           = var.target_groups
}

# For subnet ids
data "aws_subnets" "subnet_list" {
  filter {
    name   = "tag:Name"
    values = var.subnet_list
  }
}

# WAF assocation
resource "aws_wafv2_web_acl_association" "wafv2_alb" {
  count = (var.waf_arn == null) ? 0 : 1

  resource_arn = module.app_lb.lb_arn
  web_acl_arn  = var.waf_arn
}