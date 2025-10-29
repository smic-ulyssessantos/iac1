### RDS variables
rds_instance_name          = "hawkeye-database"
rds_instance_class         = "db.t3.large"
vpcid                      = "vpc-0ff4fc5f60366eb7a"
subnet_ids                 = ["subnet-0616168d38f9665cf","subnet-03171dedbb86fcbbf"]
rds_allocated_storage      = 100
aws_region                 = "ap-southeast-1"
env_name                    = "nonprod"

###  Tags Variables
tag_main_bu                 = "RETAIL"
tag_sub_bu                  = "SMRI"
tag_company_shortname       = "DAC"
tag_dept_name               = "Information Technology"
tag_app_name                = "HAWKEYE"
tag_environment             = "NONPROD"
tag_backup_value            = "d2-w2-m2"
tag_schedule_value          = "12x5 0800-2000"