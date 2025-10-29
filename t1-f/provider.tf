provider "aws" {
  region = var.aws_region
  default_tags {       # Set the mandatory tags. These should be aligned with the ITSS Cloud Governance Tagging Policy
    tags = {
      Main-BU          = var.tag_main_bu
      Sub-BU           = var.tag_sub_bu
      CompanyShortName = var.tag_company_shortname
      DepartmentName   = var.tag_dept_name
      ApplicationName  = var.tag_app_name
      Environment      = var.tag_environment
      Owner            = var.tag_owner
      Terraform        = "True"
      map-migrated     = "mig34294"
    }
  }
}

terraform {
  backend "s3" {
    bucket         = "smdc-website-prod-tfstate"
    key            = "tfstate-smdc-nature-waf"
    region         = "ap-southeast-1"
  }
}