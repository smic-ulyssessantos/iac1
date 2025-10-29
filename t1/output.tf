output "acm_regional_arn" {
  description = "ARN of the regional ACM certificate"
  value       = module.acm_regional.acm_arn
}

output "acm_cloudfront_arn" {
  description = "ARN of the CloudFront ACM certificate"
  value       = module.acm_cloudfront.acm_arn
}

output "acm_regional_validation" {
  description = "Validation DNS records for the regional ACM certificate"
  value       = module.acm_regional.acm_validation_options
}

output "acm_cloudfront_validation" {
  description = "Validation DNS records for the CloudFront ACM certificate"
  value       = module.acm_cloudfront.acm_validation_options
}
