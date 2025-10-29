resource "aws_lightsail_instance" "neoph_web" {
  name              = var.lightsail_instance_name
  availability_zone = var.lightsail_availability_zone
  blueprint_id      = var.lightsail_blueprint_id
  bundle_id         = var.lightsail_bundle_id

  user_data = <<-EOF
              #!/bin/bash
              sudo yum update -y
              EOF

  add_on {
    type          = "AutoSnapshot"
    snapshot_time = "03:00"
    status        = "Enabled"
  }


  tags = {
    Name = "secure-lightsail"
  }
}

resource "aws_lightsail_disk" "extra_disk" {
  name              = "extra-storage"
  availability_zone = "ap-southeast-1a"
  size_in_gb        = 100
}

resource "aws_lightsail_disk_attachment" "disk_attach" {
  disk_name     = aws_lightsail_disk.extra_disk.name
  instance_name = aws_lightsail_instance.neoph_web.name
  disk_path     = "/dev/xvdf"
  depends_on    = [aws_lightsail_instance.neoph_web, aws_lightsail_disk.extra_disk]
}

resource "aws_lightsail_instance_public_ports" "open_http" {
  instance_name = aws_lightsail_instance.neoph_web.name

  port_info {
    from_port = 80
    to_port   = 80
    protocol  = "tcp"
  }
}
