### Neo EC2 information
variable "aws_region" {
  description = "AWS region where the resources will be created"
  type        = string
}

variable "lightsail_instance_name" {
  description = "Name of the Lightsail instance"
  type        = string
}

variable "lightsail_blueprint_id" {
  description = "Blueprint ID for Lightsail instance"
  type        = string
}

variable "lightsail_bundle_id" {
  description = "Bundle ID for Lightsail instance"
  type        = string
}

variable "lightsail_availability_zone" {
  description = "Availability zone for Lightsail resources"
  type        = string
  default     = "ap-southeast-1a"
}

variable "lightsail_backend_port" {
  description = "Backend port for Lightsail instance"
  type        = number
  default     = 80
}

variable "env_name" {
  description = "Environment name"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "project_alias" {
  description = "Project alias for resource naming"
  type        = string
}

variable "neo_bucket_name" {
  description = "Neo bucket name"
  type        = string
}

variable "guacamole_ip" {
  description = "Guacamole IP address"
  type        = string
}

variable "cf_waf_arn" {
  description = "CloudFront WAF ARN"
  type        = string
}

variable "cf_alias_list" {
  description = "CloudFront alias list"
  type        = list(string)
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
}

variable "vpc_public_subnet_ids" {
  description = "List of public subnet IDs"
  type        = list(string)
}

variable "alb_access_log_bucket" {
  description = "ALB access log bucket name"
  type        = string
}

variable "alb_cert" {
  description = "ALB certificate ARN"
  type        = string
}

variable "acm_cert_arn" {
  description = "ACM Certificate ARN for CloudFront"
  type        = string

}

### DefaultTags
variable "tag_main_bu" {
  description = "Main Business Unit tag"
  type        = string
}

variable "tag_sub_bu" {
  description = "Sub Business Unit tag"
  type        = string
}

variable "tag_company_shortname" {
  description = "Company short name tag"
  type        = string
}

variable "tag_dept_name" {
  description = "Department name tag"
  type        = string
}

variable "tag_app_name" {
  description = "Application name tag"
  type        = string
}

variable "tag_environment" {
  description = "Environment tag"
  type        = string
}

variable "tag_owner" {
  description = "Owner tag"
  type        = string
}
