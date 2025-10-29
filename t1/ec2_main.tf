module "smdc_nature" {
  source              = "./ec2"
  
  env                 = var.env_name
  instance_name       = "nature-server"
  project_name        = var.project_alias
  instance_type       = var.smdc_wp_server_instance_type
  ami                 = var.smdc_wp_server_ami
  
  private_subnet_list = var.vpc_private_subnet_names
  preferred_subnet    = tolist(var.vpc_private_subnet_names)[0]
  availability_zone   = null
  security_group_id_list = [module.ec2_server_security_group.security_group_id]
  
  root_volume_type    = "gp3"
  # // root_volume_size    = 30
  root_volume_size    = var.smdc_wp_server_root_volume_size

  key_name                = null
  disable_api_termination = false

  instance_profile_name   = "smdc-nature-ec2-role-${var.env_name}"
  
  tag_scheduler_value  = var.tag_schedule_value
  tag_ec2_backup_value = var.tag_backup_value

  # # Secondary volume (/app)
  # ebs_block_devices = [
  #   {
  #     device_name           = "/dev/sdh"  # shows up as /dev/xvdh
  #     volume_type           = "gp3"
  #     volume_size           = 30
  #     delete_on_termination = false
  #     encrypted             = true
  #   }
  # ]

  # User data script to format and mount the /app disk
  user_data = <<-EOF
    #!/bin/bash
    mkfs -t xfs /dev/sdj
    mkdir -p /app
    mount /dev/sdj /app
    echo "/dev/sdj /app xfs defaults,nofail 0 2" >> /etc/fstab
  EOF
}


#Get the instance placement info (including AZ)
# data "aws_instances" "smdc_nature" {
#   instance_tags = {
#     Name = "${var.project_alias}-nature-server-${var.env_name}"
#   }
#   filter {
#     name   = "instance-state-names"
#     values = ["running"]
#   }
#   depends_on = [ module.smdc_nature ]
# }

# resource "aws_ebs_volume" "app_data" {
#   availability_zone = data.aws_instances.smdc_nature.id
#   //availability_zone = "ap-southeast-1a"
#   size              = 30
#   type              = "gp3"
#   encrypted         = true

#   tags = {
#     Name = "${var.project_alias}-app-ebs-${var.env_name}"
#   }

#   lifecycle {
#     prevent_destroy = true
#   }
# }

# resource "aws_volume_attachment" "app_data" {
#   device_name = "/dev/sdh" # shows up as /dev/xvdh in Amazon Linux 2
#   volume_id   = aws_ebs_volume.app_data.id
#   instance_id = data.aws_instance.smdc_nature.id
#   force_detach = true

#   lifecycle {
#     create_before_destroy = true
#   }
# }

locals {
   ebs_volumes = {
     for vol in var.additional_ebs_volumes :
     vol.name_suffix => vol
   }
}

# Create additional EBS volume -> Because there is no support for additional EBS in ec2 module version 6.0.2
 resource "aws_ebs_volume" "additional" {
   for_each = local.ebs_volumes

   availability_zone = each.value.availability_zone
   size              = each.value.size
   type              = each.value.type
   encrypted         = each.value.encrypted

  //  lifecycle {
  //    prevent_destroy = true
  //  }

  tags = {
    Name = "${var.project_alias}-${each.value.name_suffix}-ebs-${var.env_name}"
  }
}
 resource "aws_volume_attachment" "additional" {
  
  for_each = local.ebs_volumes
  device_name = each.value.device_name
   volume_id   = aws_ebs_volume.additional[each.key].id
   instance_id = module.smdc_nature.instance_id
   force_detach = true

  //  lifecycle {
  //    create_before_destroy = true
  // }
}
