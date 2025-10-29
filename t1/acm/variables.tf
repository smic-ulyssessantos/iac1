###########
#  ACM
###########

variable "region" {
  description = "AWS region where to create the certificate. CloudFront supports N. Virginia (us-east-1) Region only. Defaults to us-east-1"
  type        = string
  default     = "us-east-1"
}

variable "domain_name" {
  description = "A domain name for which the certificate should be issued"
  type        = string
  default     = ""
}

variable "subject_alternative_name_list" {
  description = "A list of domains that should be SANs in the issued certificate"
  type        = list(string)
  default     = []
}

variable "domain_zone_id" {
  description = "The ID of the hosted zone to contain this record. Required when validating via Route53"
  type        = string
  default     = ""
}

variable "validate_certificate" {
  type        = bool
  default     = true
}