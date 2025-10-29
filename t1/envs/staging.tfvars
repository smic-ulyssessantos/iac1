aws_region               = "ap-southeast-1"

env_name                 = "staging"
project_alias            = "smdc-nature"

vpcid                    = "vpc-02d2f5885ef6c56ea"
vpc_private_subnet_names = ["smdc-website-nonprod-NonProd-Private-1a", "smdc-website-nonprod-NonProd-Private-1b"]
vpc_public_subnet_names  = ["smdc-website-nonprod-NonProd-Public-1a", "smdc-website-nonprod-NonProd-Public-1b"]
privatesubnetidlist      = ["subnet-0062596d5d151974f", "subnet-0ee757af71324a6b2" ]

# EC2 Parameters
smdc_wp_server_ami              = "ami-0b9a8f66c3552502a" //(golden-image-al2023-cis-hardened-qualys-manage-engine-cw-tmds)
smdc_wp_server_instance_type    = "t3a.medium"
smdc_wp_server_root_volume_size = 30
tag_schedule_value              = "running" //"9x5 0900-1800"update Aug 4
tag_backup_value                = "d2-w1-m1"
iam_instance_profile            = "smdc-nature-ec2-role-staging"

# EC2 EBS volumes
additional_ebs_volumes = [
  {
    name_suffix       = "smdc-nature-appserver1"
    size              = 30
    device_name       = "/dev/sdj"
    availability_zone = "ap-southeast-1a"
    type              = "gp3"
    encrypted         = true
  }
  // {
  //   name_suffix       = "wp-appserver2"
  //   size              = 30
  //   device_name       = "/dev/sdk"
  //   availability_zone = "ap-southeast-1a"
  //   type              = "gp3"
  //   encrypted         = true
  // }
]

# ALB parameters
# waf_regional_arn          = "arn:aws:wafv2:ap-southeast-1:560539112727:regional/webacl/smdc-website-regional-prod-waf/7d4b0b6f-87aa-439e-ad49-33e8aa5b7401"
alb_cert                  = "arn:aws:acm:ap-southeast-1:348144893159:certificate/e6b81fbc-e8f4-419c-a98e-186a03b04d57"
smdc_nature_instance_id  = "i-0c60cc89875f78961"

# s3 parameters
smdcnature_bucket_name                         = "staging.smdcnature.com"
# smdcwebsite_bucket_policy                       = "s3-smdc-website-bucket-prod.json"
# smdcwebsite_bucket_cloudtrail_cw_log_group_role = "arn:aws:iam::348144893159:role/CloudTrailforCloudWatchLogGroupRole"
# alb_access_log_bucket                           = "staging.smdc.com-alb-access-logging"

# sg parameters
vpc_cidr                 = "10.52.87.0/25"
guacamole_ip             = "10.143.247.62/32"
rds_sg                   = ""

# ACM
acm_cert_arn            = "arn:aws:acm:us-east-1:348144893159:certificate/5693139b-c395-412d-9b21-b02b41284a8e"

# cf parameters
cf_alias_list               = ["staging.smdcnature.com"]
cf_signatures_alias_list    = ["staging.smdcnature.com", "www.smdcnature.com"]
cf_waf_arn                  = "arn:aws:wafv2:us-east-1:348144893159:global/webacl/smdc-nature-global-staging-waf/a4a723a1-7f76-4450-90cd-9eb1bbebe3ac"
# root_object                 = "index.php"

# Common Mandatory tags
tag_main_bu           = "SM PRIME"
tag_sub_bu            = "SMPH"
tag_company_shortname = "SMDC"
tag_dept_name         = "Information Technology"
tag_app_name          = "SMDC Nature"
tag_environment       = "Staging"
tag_owner             = "ITSS DevOps"