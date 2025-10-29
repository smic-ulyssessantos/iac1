module "acm_regional" {
  source                        = "./acm"
  
  region                        = var.aws_region
  
  domain_zone_id                = null
  validate_certificate          = false
  
  domain_name                   = "staging.smdcnature.com"
  subject_alternative_name_list = ["staging.smdcnature.com", "*.staging.smdcnature.com"]
}

module "acm_cloudfront" {
  source                        = "./acm"
  region                        = "us-east-1"
  domain_zone_id                = null
  validate_certificate          = false
  domain_name                   = "staging.smdcnature.com"
  subject_alternative_name_list = ["staging.smdcnature.com", "*.staging.smdcnature.com"]
}