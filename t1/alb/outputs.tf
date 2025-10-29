##################
#      ALB
##################

output "alb_id" {
  description = "The ID and ARN of the load balancer we created." 
  value       = module.app_lb.lb_id
}

output "alb_dns" {
  description = "The DNS name of the load balancer."
  value       = module.app_lb.lb_dns_name
}

output "http_tcp_listener_ids" {
  description = "The IDs of the TCP and HTTP load balancer listeners created."
  value       = module.app_lb.http_tcp_listener_ids
}

output "https_listener_ids" {
  description = "The IDs of the load balancer listeners created."
  value       = module.app_lb.https_listener_ids
}

output "target_group_arns" {
  description = "ARNs of the target groups. Useful for passing to your Auto Scaling group."
  value       = module.app_lb.target_group_arns
}