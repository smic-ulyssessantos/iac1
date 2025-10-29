###########
#  ACM
###########

output "acm_arn" {
  description = "The ARN of the certificate"
  value       = module.acm_route53_validation.acm_certificate_arn
}
