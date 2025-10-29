module "alb_security_group" {
  source              = "./security_group"

  env                 = var.env_name
  name                = "smdc-nature-staging-alb-sg" # Name that will be associated with security group name. Should follow this format: <purpose>-<resource>
  description         = "Security group for ALB"
  project_name        = var.project_alias        
  vpc_id              = var.vpcid
  
  ingress_rules = [
    {
      protocol        = "tcp"
      from_port       = 80
      to_port         = 80
      security_groups = []
      cidr_blocks     = ["0.0.0.0/0"]
      description     = ""
    },
    {
      protocol        = "tcp"
      from_port       = 443
      to_port         = 443
      security_groups = []
      cidr_blocks     = ["0.0.0.0/0"]
      description     = ""
    }
    
  ]
  
  # egress_rules = [
  #   {
  #     protocol        = "tcp"
  #     from_port       = 80
  #     to_port         = 80
  #     security_groups = [""]
  #     cidr_blocks     = []
  #     description     = "SMDC EC2 SG"
  #   }
  # ]
}

# To use the output attributes of the created module above: module.<module name>.<output attribute from security_group template>
# e.g.: module.alb_security_group.security_group_id

output alb_sg_id { value = module.alb_security_group.security_group_id }


//------ This module creates a security group for ec2 server
module "ec2_server_security_group" {
  source              = "./security_group"
  depends_on          = [module.alb_security_group]
  env                 = var.env_name
  name                = "smdc-nature-ec2-server-sg" # Name that will be associated with security group name. Should follow this format: <purpose>-<resource>
  description         = "Security group for EC2 nature Server"
  project_name        = var.project_alias        
  vpc_id              = var.vpcid
  
  ingress_rules = [
    {
      protocol        = "tcp"
      from_port       = 22
      to_port         = 22
      security_groups = []
      cidr_blocks     = [var.guacamole_ip]
      description     = "Guacamole"
    },
    {
      protocol        = "tcp"
      from_port       = 22
      to_port         = 22
      security_groups = []
      cidr_blocks     = ["10.143.0.0/16"]
      description     = "Guacamole v2"
    },
    {
      protocol        = "tcp"
      from_port       = 80
      to_port         = 80
      security_groups = [module.alb_security_group.security_group_id]
      cidr_blocks     = []
      description     = "nature ALB"
    }
  ]
  
  egress_rules = [
    {
      protocol        = "tcp"
      from_port       = 22
      to_port         = 22
      security_groups = []
      cidr_blocks     = [var.vpc_cidr]
      description     = "Own VPC"
    },
    {
      protocol        = "tcp"
      from_port       = 80
      to_port         = 80
      security_groups = []
      cidr_blocks     = ["0.0.0.0/0"]
      description     = ""
    },
    {
      protocol        = "tcp"
      from_port       = 443
      to_port         = 443
      security_groups = []
      cidr_blocks     = ["0.0.0.0/0"]
      description     = ""
    },
    {
      protocol        = "tcp"
      from_port       = 3306
      to_port         = 3306
      security_groups = ["sg-059b7a2cdb5290f08"] //[var.rds_sg]
      description     = "RDS"
    }
  ]
}