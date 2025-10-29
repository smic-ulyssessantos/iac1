provider "aws" {
  region = var.aws_region
  default_tags {       # Set the mandatory tags. These should be aligned with the ITSS Cloud Governance Tagging Policy
    tags = {
      Main-BU          = var.tag_main_bu
      Sub-BU           = var.tag_sub_bu
      CompanyShortName = var.tag_company_shortname
      DepartmentName   = var.tag_dept_name
      #ProjectName      = var.tag_project_name
      ApplicationName  = var.tag_app_name
      Environment      = var.tag_environment
      #Owner            = var.tag_owner
      Terraform        = "True"
      map-migrated     = "comm34294"
      backup           = var.tag_backup_value
      Schedule         = var.tag_schedule_value
    }
  }
}

terraform {
  backend "s3" {
    bucket         = "dac-hawkeye-prod-tfstate"
    key            = "tfstate-postgresql/rds.tfstate"
    region         = "ap-southeast-1"
  }
}