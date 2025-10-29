aws_region               = "ap-southeast-1"

env_name                 = "staging"
project_alias            = "smdc-nature"

waf_logging_enabled         = true
waf_logging_enable_graylog  = true
waf_logging_graylog_sqs_arn = "arn:aws:sqs:ap-southeast-1:969612739493:AWSWAFtoGL"
waf_ip_whitelisting_list = [
    "136.158.230.66/32", //make developers
    "136.158.230.50/32", // make developers
    "13.212.33.34/32",// make developers
    "110.54.160.211/32",// make developers
    "112.198.68.92/32",// make developers
    "112.198.71.229/32",// make developers
    "122.54.112.204/32",// make developers
    "13.213.139.62/32",// make developers
    "136.158.31.129/32",// make developers
    "136.226.236.201/32",// make developers
    "18.138.201.142/32",// make developers
    "202.57.56.243/32", // make developers
    "3.1.199.90/32", // make developers
    "49.145.201.2/32", // make developers
    "112.202.250.247/32",// make developers
    "167.103.161.229/32",// make developers
    "49.145.198.40/32", // make developers
    "110.54.133.131/32",
    "110.54.135.61/32",
    "110.54.161.178/32",
    "120.28.165.5/32",
    "122.53.158.66/32",
    "13.232.175.73/32",
    "13.251.205.206/32",
    "135.158.239.65/32",
    "136.226.228.0/23",
    "136.226.228.244/32",
    "136.226.229.1/32",
    "136.226.235.33/32",
    "165.225.112.155/32",
    "165.225.113.71/32",
    "202.57.59.56/32",
    "209.35.161.38/32",
    "49.145.201.73/32"
]

# Common Mandatory tags
tag_main_bu           = "SM PRIME"
tag_sub_bu            = "SMPH"
tag_company_shortname = "SMDC"
tag_dept_name         = "Information Technology"
tag_app_name          = "SMDC Website Migration"
tag_environment       = "Staging"
tag_owner             = "ITSS DevOps"