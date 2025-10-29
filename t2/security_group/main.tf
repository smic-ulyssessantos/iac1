####################
#  Security Group
####################

resource "aws_security_group" "resource_sg" {
  name        = "${var.project_name}-${var.name}-${var.env}-sg"
  description = var.description
  vpc_id      = var.vpc_id

  dynamic "ingress" {
    for_each = var.ingress_rules
    content {
      protocol        = ingress.value.protocol
      from_port       = ingress.value.from_port
      to_port         = ingress.value.to_port
      security_groups = ingress.value.security_groups
      cidr_blocks     = ingress.value.cidr_blocks
      description     = ingress.value.description
    }
  }

  dynamic "egress" {
    for_each = var.egress_rules
    content {
      protocol        = egress.value.protocol
      from_port       = egress.value.from_port
      to_port         = egress.value.to_port
      security_groups = egress.value.security_groups
      cidr_blocks     = egress.value.cidr_blocks
      description     = egress.value.description
    }
  }
}
