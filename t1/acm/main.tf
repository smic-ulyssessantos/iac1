###########
#  ACM
###########

provider "aws" {
  region  = var.region
}

module "acm_route53_validation" {
  source = "github.com/terraform-aws-modules/terraform-aws-acm.git?ref=1aed29f"
  
  domain_name               = var.domain_name
  zone_id                   = var.domain_zone_id
  subject_alternative_names = var.subject_alternative_name_list
  
  create_route53_records    = false
  validate_certificate      = var.validate_certificate
  validation_method         = "DNS"
  
  wait_for_validation       = false
}