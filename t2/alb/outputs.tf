# ##################
# #      ALB
# ##################

# output "alb_id" {
#   description = "The ID and ARN of the load balancer we created."
#   value       = module.app_lb.lb_id
# }

# output "alb_dns" {
#   description = "The DNS name of the load balancer."
#   value       = module.app_lb.lb_dns_name
# }

# # output "http_tcp_listener_ids" {
# #   description = "The IDs of the TCP and HTTP load balancer listeners created."
# #   value       = module.app_lb.http_tcp_listener_ids
# # }

# output "https_listener_ids" {
#   description = "The IDs of the load balancer listeners created."
#   value       = module.app_lb.https_listener_ids
# }

# output "target_group_arns" {
#   description = "ARNs of the target groups. Useful for passing to your Auto Scaling group."
#   value       = module.app_lb.target_group_arns
# }

#########################
# ALB Wrapper Module Outputs (universal)
#########################

# Load Balancer identifiers
output "lb_id" {
  description = "The ID of the ALB"
  value       = module.app_lb.lb_id
}

output "lb_arn" {
  description = "The ARN of the ALB"
  value       = module.app_lb.lb_arn
}

# DNS name (handle both modern and legacy field names)
output "dns_name" {
  description = "The DNS name of the ALB"
  value = try(
    module.app_lb.lb_dns_name,
    module.app_lb.dns_name,
    null
  )
}

# Hosted zone ID (handle both modern and legacy field names)
output "zone_id" {
  description = "The Route53 Zone ID of the ALB"
  value = try(
    module.app_lb.lb_zone_id,
    module.app_lb.zone_id,
    null
  )
}

# Security group ID (handle both modern and legacy field names)
output "security_group_id" {
  description = "The security group ID associated with the ALB"
  value = try(
    module.app_lb.lb_security_group_id,
    module.app_lb.security_group_id,
    null
  )
}

# Target group ARNs
output "target_group_arns" {
  description = "Target group ARNs associated with this ALB"
  value       = try(module.app_lb.target_group_arns, [])
}

# HTTPS listener IDs
output "https_listener_ids" {
  description = "HTTPS listener IDs created by this ALB"
  value       = try(module.app_lb.https_listener_ids, [])
}
