variable "aws_region" {

}

variable "env_name" {

}

# variable "project_alias" {

# }

variable "vpcid" {
  description = "The ID of the existing VPC"
  type        = string
}

# variable "vpc_private_subnet_names" {
  
# }

variable "rds_instance_class" {
  
}
# variable "rds_source_sg_list" {
  
# }

# variable "rds_cidr_list" {
  
# }

variable "subnet_ids" {
  type        = list(string)
}

variable "rds_instance_name" {
  
}

variable "rds_allocated_storage" {
  
}
variable "rds_replica_allocated_storage" {
  
}



#Common Mandatory tags

variable "tag_schedule_value" {
  
}

variable "tag_backup_value" {
  
}

variable "tag_main_bu" {
  
}

variable "tag_sub_bu" {
  
}

variable "tag_company_shortname" {
  
}

variable "tag_dept_name" {
  
}

# variable "tag_project_name" {
  
# }

variable "tag_app_name" {
  
}

variable "tag_environment" {
  
}

# variable "tag_owner" {
  
# }