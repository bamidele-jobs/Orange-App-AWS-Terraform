# Retrieve the latest Amazon Linux 2023 AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

#Orange App Launch Template and Auto Scaling Group
resource "aws_launch_template" "app" {
  name_prefix   = "Orange-App-LT-"
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type
  key_name      = var.key_name

  vpc_security_group_ids = [
    aws_security_group.Orange-App-SG.id
  ]

  # Run the Apache bootstrap script on instance launch
  user_data = base64encode(
    file("${path.module}/bootstrap.sh")
  )

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "Orange-App-Server"
    }
  }

  tags = {
    Name = "Orange-App-Launch-Template"
  }
}


