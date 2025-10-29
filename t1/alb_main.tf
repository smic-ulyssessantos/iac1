data "aws_ssm_parameter" "secret_header" {
  name = "/${var.env_name}/smdc-nature/cf_secret_header"
}
module "alb" {
  source              = "./alb"
  
  env                 = var.env_name
  vpc_id              = var.vpcid
  project_name        = var.project_alias
  alb_name            = "smdc-nature-lb"
  
  alb_internal        = false
  
  security_group_list = [module.alb_security_group.security_group_id]
  subnet_list         = var.vpc_public_subnet_names

  //waf_arn             = var.waf_regional_arn

  access_logs_enabled       = true
  // access_logs_bucket_name   = var.alb_access_log_bucket
  access_logs_prefix        = "prefix"


  http_tcp_listeners = [
    {
      port        = 80
      protocol    = "HTTP"
      action_type = "redirect"
      //target_group_index = 0 ## tobe remove when using the redirect action in action_type
      redirect = {
        port        = "443"
        protocol    = "HTTPS"
        status_code = "HTTP_301"
      }
    }
  ]
  
  https_listeners = [
    {
      port               = 443
      protocol           = "HTTPS"
      ssl_policy         = "ELBSecurityPolicy-TLS13-1-2-2021-06"
      //certificate_arn    = var.alb_cert
      certificate_arn    = module.acm_regional.acm_arn
      action_type        = "fixed-response"
      fixed_response = {
        content_type = "text/plain"
        message_body = "Not found. Contact Administrator."
        status_code  = "404"
      }
    }
  ]
  
  target_groups = [
    # target_group_index 0
    {
      name                 = "smdc-nature-tg-${var.env_name}"
      backend_protocol     = "HTTP"
      backend_port         = 80
      target_type          = "instance"
      deregistration_delay = 300
      
      health_check = {
        enabled             = true
        interval            = 30
        path                = "/health"
        port                = "80"
        healthy_threshold   = 5
        unhealthy_threshold = 10
        timeout             = 5
        protocol            = "HTTP"
        matcher             = "200,301,302"
      }

      protocol_version = "HTTP1"
      targets = {
        smdc_wp = {
          target_id = module.smdc_nature.instance_id
          port      = 80
        }
      }

      stickiness = {
          enabled  = false
          type = "lb_cookie"
      }
    }
  ]

  https_listener_rules = [
    {
      https_listener_index = 0
      actions = [
        {
          type               = "forward"
          target_group_index = 0
        }
      ]
      conditions = [
        {
          http_headers = [
            {
              http_header_name = "smdcweb-xx"
              values           = [data.aws_ssm_parameter.secret_header.value]
            }
          ]
        },
        {
          host_headers = ["staging.smdcnature.com"]
        },
        {
          path_patterns = ["/wp/*"]
        }
      ]
    },
    {
      https_listener_index = 0
      actions = [
        {
          type               = "forward"
          target_group_index = 0
        }
      ]
      conditions = [
        {
          http_headers = [
            {
              http_header_name = "smdcweb-xx"
              values           = [data.aws_ssm_parameter.secret_header.value]
            }
          ]
        },
        {
          host_headers = ["staging.smdcnature.com"]
        }
      ]
    }
  ]
  # depends_on = [ module.smdc_nature ]
}

### AWS ALB with HTTP/2 support only
# module "alb" {
#   source              = "./alb"
  
#   env                 = var.env_name
#   vpc_id              = var.vpcid
#   project_name        = var.project_alias
#   alb_name            = "smdc-nature-lb"
  
#   alb_internal        = false
  
#   security_group_list = [module.alb_security_group.security_group_id]
#   subnet_list         = var.vpc_public_subnet_names

#   access_logs_enabled = true
#   access_logs_prefix  = "prefix"

#   # Only HTTP listener (no redirect, no HTTPS)
#   http_tcp_listeners = [
#     {
#       port        = 80
#       protocol    = "HTTP"
#       action_type = "forward"
#       target_group_index = 0
#     }
#   ]
  
#   # Remove/disable https_listeners completely
#   https_listeners       = []
#   https_listener_rules  = []

#   target_groups = [
#     {
#       name                 = "smdc-nature-tg-${var.env_name}"
#       backend_protocol     = "HTTP"
#       backend_port         = 80
#       target_type          = "instance"
#       deregistration_delay = 300
      
#       health_check = {
#         enabled             = true
#         interval            = 30
#         path                = "/health"
#         port                = "80"
#         healthy_threshold   = 5
#         unhealthy_threshold = 10
#         timeout             = 5
#         protocol            = "HTTP"
#         matcher             = "200,301,302"
#       }

#       protocol_version = "HTTP1"
#       targets = {
#         smdc_wp = {
#           target_id = module.smdc_nature.instance_id
#           port      = 80
#         }
#       }

#       stickiness = {
#         enabled = false
#         type    = "lb_cookie"
#       }
#     }
#   ]
# }
