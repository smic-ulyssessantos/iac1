variable "aws_region" {

}

variable "env_name" {

}

variable "project_alias" {

}

variable "vpcid" {

}

variable "vpc_private_subnet_names" {
  
}

variable "vpc_public_subnet_names" {
    
}

variable "vpc_cidr" {

 }

// variable "waf_regional_arn" {
    
// }

variable "alb_cert" {

}

# ACM
variable "acm_cert_arn" {
    
}

variable "smdc_nature_instance_id" {

}

# variable "wp_signatures_instance_id" {

# }

# sg parameters
variable "guacamole_ip" {
    
}

variable "rds_sg" {
    
}

// variable "nessus_ip_list" {
    
// }

# s3 parameters

variable "smdcnature_bucket_name" {

}

// variable "smdcwebsite_bucket_policy" {
    
// }

// variable "smdcwebsite_bucket_cloudtrail_cw_log_group_role" {
    
// }

// variable "alb_access_log_bucket" {
    
// }

# cf parameters
variable "cf_alias_list" {

}

variable "cf_signatures_alias_list" {

}

variable "cf_waf_arn" {

}

// variable "root_object" {

// }

variable "iam_instance_profile" {

}

variable "privatesubnetidlist" {
    
}

# Common Mandatory tags

variable "tag_main_bu" {
  
}

variable "tag_sub_bu" {
  
}

variable "tag_company_shortname" {
  
}

variable "tag_dept_name" {
  
}

variable "tag_app_name" {
  
}

variable "tag_environment" {
  
}

variable "tag_owner" {
  
}

variable "tag_schedule_value" {
  
}

variable "tag_backup_value" {
  
}

# EC2 parameters
variable "smdc_wp_server_ami" {

}

variable "smdc_wp_server_instance_type" {

}

variable "smdc_wp_server_root_volume_size" {
    
}
variable "additional_ebs_volumes" {
   description = "List of additional EBS volumes to attach"
   type = list(object({
     name_suffix     = string
     size            = number
     device_name     = string
     availability_zone = string
     type            = string
     encrypted       = bool
   }))
}

variable "secret_header" {
  description = "Secret header value for ALB forwarding"
  type        = string
  default     = null
}