### RDS variables
rds_instance_name          = "hawkeye-database"
rds_instance_class         = "db.m5.large"
vpcid                      = "vpc-00e862c272ccc3213"
subnet_ids                 = ["subnet-09a0a3324a65aa1c3","subnet-09d515274f0da4d32"]
rds_allocated_storage      = 100
rds_replica_allocated_storage      = 100
aws_region                 = "ap-southeast-1"
env_name                    = "prod"

###  Tags Variables
tag_main_bu                 = "RETAIL"
tag_sub_bu                  = "SMRI"
tag_company_shortname       = "DAC"
tag_dept_name               = "Information Technology"
tag_app_name                = "HAWKEYE"
tag_environment             = "PROD"
tag_backup_value            = "d2-w2-m2"
tag_schedule_value          = "12x5 0800-2000"