###########
#  ACM
###########

output "acm_arn" {
  description = "The ARN of the certificate"
  value       = module.acm_route53_validation.acm_certificate_arn
}

output "acm_validation_options" {
  description = "DNS validation records for manual setup"
  value       = module.acm_route53_validation.validation_domains
}
