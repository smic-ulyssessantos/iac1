########################################
# Application Load Balancer (ALB) Main
########################################

module "alb" {
  source = "./alb" # Path to your ALB wrapper module

  # ===== Environment and Naming =====
  env          = var.env_name
  vpc_id       = var.vpc_id
  project_name = var.project_alias
  alb_name     = "neo-websiteprod-albv2"

  # ===== Network and Security =====
  alb_internal        = false
  security_group_list = [module.alb_security_group.security_group_id]  # ✅ Fixed SG output
  subnet_list         = var.vpc_public_subnet_ids                      # public subnets for ALB

  # ===== Access Logs (optional) =====
  access_logs_enabled = false                                          # set true if using S3 bucket
  access_logs_prefix  = "alb-access"
  # access_logs_bucket_name = "your-log-bucket-name"

  # ===== HTTP Listener (redirect to HTTPS) =====
  http_tcp_listeners = [
    {
      port        = 80
      protocol    = "HTTP"
      action_type = "redirect"
      redirect = {
        port        = "443"
        protocol    = "HTTPS"
        status_code = "HTTP_301"
      # action_type = "fixed-response"

      # fixed_response = {
      #   content_type = "text/plain"
      #   message_body = "Not Found"
      #   status_code  = "404"
      }
    }
  ]

  # ===== HTTPS Listener =====
  https_listeners = [
    {
      port               = 443
      protocol           = "HTTPS"
      certificate_arn    = var.alb_cert
      ssl_policy         = "ELBSecurityPolicy-TLS13-1-2-2021-06"
      target_group_index = 0  # forward to first target group below
      action_type        = "fixed-response"
      fixed_response = {
        content_type = "text/plain"
        message_body = "Not found. Contact Administrator."
        status_code  = "404"
      }
    }
  ]

  # ===== Target Groups (example) =====
  target_groups = [
    {
      name_prefix         = "neo-ls"
      backend_protocol    = "HTTP"
      backend_port        = 80
      target_type         = "ip"
      deregistration_delay = 30

      health_check = {
        enabled             = true
        path                = "/"
        protocol            = "HTTP"
        port                = "traffic-port"
        healthy_threshold   = 2
        unhealthy_threshold = 2
        timeout             = 5
        interval            = 30
        matcher             = "200-399"
      }

      # Lightsail target attachment (private IP)
      targets = {
        lightsail_instance = {
          target_id = aws_lightsail_instance.neoph_web.private_ip_address
          port      = 80
          availability_zone = "all"
        }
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
              http_header_name = "neoweb-xx"
              values           = [data.aws_ssm_parameter.secret_header.value]
            }
          ]
        },
        {
          host_headers = ["prd.neooffice.ph", "www.neooffice.ph", "neooffice.ph"]
        }
      ]
    }
  ]
}

########################################
# Outputs
########################################

output "alb_dns_name" {
  description = "Public DNS name of the ALB"
  value       = module.alb.dns_name
}

output "alb_security_group_id" {
  description = "Security Group ID used by ALB"
  value       = module.alb.security_group_id
}

output "alb_target_group_arns" {
  description = "Target group ARNs associated with this ALB"
  value       = module.alb.target_group_arns
}
