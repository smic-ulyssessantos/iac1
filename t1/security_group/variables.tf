####################
#  Security Group
####################

variable "env" {
  description = "Value for the Environment (e.g. prod, staging, uat, develop)"
  type        = string
  default     = "develop"
}

variable "name" {
  description = "Name that will be associated with security group name. Should follow this format: <purpose>-<resource> Example: bastion-ec2"
  type        = string
  default     = ""
}

variable "description" {
  description = "Security group description"
  type        = string
  default     = "security group"
}

variable "project_name" {
  description = "Name of the project that will be associated with security group name"
  type        = string
  default     = ""
}

variable "vpc_id" {
  description = "VPC id"
  type        = string
  default     = ""
}

variable "ingress_rules" {
  description = "List of inbound rules"
  type        = set(object({
    protocol       = string
    from_port       = number
    to_port         = number
    security_groups = list(string)
    cidr_blocks     = list(string)
    description     = string
  }))
  default     = []
  
  # see sample below
  
  # ingress_rules = [
  #   {
  #     protocol        = "tcp"
  #     from_port       = 80
  #     to_port         = 80
  #     security_groups = ["<sg-id>", "<sg-id>"]
  #     cidr_blocks     = ["<ip-address>"]
  #     description     = "put description here"
  #   },
  #   {
  #     protocol        = "tcp"
  #     from_port       = 443
  #     to_port         = 443
  #     security_groups = ["<sg-id>"]
  #     description     = "put description here"
  #   }
  # ]
}

variable "egress_rules" {
  description = "List of outbound rules"
  type        = set(object({
    protocol       = string
    from_port       = number
    to_port         = number
    security_groups = list(string)
    cidr_blocks     = list(string)
    description     = string
  }))
  default     = []
  
  # see sample below
  
  # egress_rules = [
  #   {
  #     protocol        = "-1"
  #     from_port       = 0
  #     to_port         = 0
  #     security_groups = ["<sg-id>", "<sg-id>"]
  #     cidr_blocks     = ["<ip-address>"]
  #     description     = "put description here"
  #   }
  # ]
}