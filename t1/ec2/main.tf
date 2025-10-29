####################
# EC2 Module
####################

module "ec2" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "6.0.2" # or latest available
  
  name                        = "${var.project_name}-${var.instance_name}-${var.env}"
  ami                         = var.ami
  instance_type               = var.instance_type
  subnet_id                   = (var.preferred_subnet != null && var.preferred_subnet != "") ? tolist(data.aws_subnets.private_subnet.ids)[0] : tolist(data.aws_subnets.private_subnet_list.ids)[0]
  availability_zone           = var.availability_zone
  vpc_security_group_ids      = var.security_group_id_list
  create_security_group       = false
  associate_public_ip_address = false
  disable_api_termination     = var.disable_api_termination
  
  key_name                    = var.key_name
  iam_instance_profile        = var.instance_profile_name

  root_block_device = {
    volume_type           = var.root_volume_type
    volume_size           = var.root_volume_size
    delete_on_termination = false
    encrypted             = true
  }


  user_data_base64 = ((var.user_data == null) ? null : base64encode(var.user_data))
  
  tags = {
    Name        = "${var.project_name}-${var.instance_name}-${var.env}"
    Patch       = "Yes"
    Schedule    = var.tag_scheduler_value
    backup      = var.tag_ec2_backup_value
  }

}

# For subnet id

data "aws_subnets" "private_subnet_list" {
  filter {
    name   = "tag:Name"
    values = var.private_subnet_list
  }
}

data "aws_subnets" "private_subnet" {
  filter {
    name   = "tag:Name"
    values = var.preferred_subnet == null ? [] : [var.preferred_subnet]
  }
}