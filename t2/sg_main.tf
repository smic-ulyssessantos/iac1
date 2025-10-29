module "alb_security_group" {
  source = "./security_group"

  env          = var.env_name
  name         = "neo" # Name that will be associated with security group name. Should follow this format: <purpose>-<resource>
  description  = "Security group for ALB"
  project_name = var.project_alias
  vpc_id       = var.vpc_id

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

  egress_rules = [
    {
      protocol        = "tcp"
      from_port       = 80
      to_port         = 80
      security_groups = []
      cidr_blocks     = ["172.26.0.0/16", "172.31.0.0/16"]
      description     = "Lightsail CIDR"
    }
  ]
}

# To use the output attributes of the created module above: module.<module name>.<output attribute from security_group template>
# e.g.: module.alb_security_group.security_group_id

output "alb_sg_id" { value = module.alb_security_group.security_group_id }