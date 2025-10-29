aws_region = "ap-southeast-1"

env_name      = "prod"
project_alias = "npmi"
vpc_id        = "vpc-06c8b4f8e0ce9f11f"
//vpc_private_subnet_names = ["subnet-0113d627273f24000", "subnet-0970c66be9011d6d1"]
vpc_public_subnet_ids = ["subnet-0e54b89d970292bb1", "subnet-0008d53f6a3e7b585"]
//privatesubnetidlist      = ["10.143.162.208/28", "10.143.162.192/28"]
//publicsubnetidlist       = ["10.143.162.128/28", "10.143.162.144/28"]   
# Lightsail instance parameters
lightsail_backend_port  = 80
lightsail_instance_name = "neoph-web"
lightsail_blueprint_id  = "amazon_linux_2"
lightsail_bundle_id     = "medium_2_0" # 4GB RAM, 2 vCPUs, medium_2_0 (80GB SSD)
//lightsail_key_pair_name = "neo-keypair"
lightsail_availability_zone = "ap-southeast-1a"

# ALB parameters
alb_cert = "arn:aws:acm:ap-southeast-1:506259712785:certificate/a6266fc4-7203-4926-a8b4-044969ebba08"

# s3 parameters
neo_bucket_name = "neoooffice.ph"
#neowebsite_bucket_policy                       = ""
#neowebsite_bucket_cloudtrail_cw_log_group_role = ""
alb_access_log_bucket = "npmi-neo-alb-access-logs"


# sg parameters
vpc_cidr     = "10.143.162.128/25"
guacamole_ip = "10.143.247.62/32"

# Cloudfront ACM
acm_cert_arn = "arn:aws:acm:us-east-1:506259712785:certificate/74011f64-9108-4f3d-aacf-757d9b4515de"

# cf parameters
cf_alias_list = ["neooffice.ph", "*.neooffice.ph"] # Fixed array syntax with quotes
cf_waf_arn    = "arn:aws:wafv2:us-east-1:506259712785:global/webacl/smic-neo-global-prod-waf/686887e1-9642-45f9-a21a-7489f2a03391"

# Common Mandatory tags
tag_main_bu           = "SMIC"
tag_sub_bu            = "NEO"
tag_company_shortname = "NEO"
tag_dept_name         = "Information Technology"
tag_app_name          = "SMIC NEO Website Migration"
tag_environment       = "Production"
tag_owner             = "ITSS DevOps"