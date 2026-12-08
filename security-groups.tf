resource "aws_security_group" "bastionhost" {
  name        = "Orange-BastionHost-SG"
  description = "Administrative SSH access"
  vpc_id      = aws_vpc.orange.id

  ingress {
    description = "SSH from my Mac public IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_public_ip]
  }
  egress {
    description = "BastionHost SSH access to Orange Private Subnets"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"

    cidr_blocks = [
      aws_subnet.orange-private-subnet2a.cidr_block,
    aws_subnet.orange-private-subnet2b.cidr_block]
  }
  tags = {
    Name = "Orange-BastionHost-SG"
  }
}

resource "aws_security_group" "orange-app-alb" {
  name        = "Orange-App-ALB-SG"
  description = "Internet access to Orange App ALB"
  vpc_id      = aws_vpc.orange.id

  ingress {
    description = "HTTP from internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "HTTP to orange application instances"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [
      aws_subnet.orange-private-subnet2a.cidr_block,
    aws_subnet.orange-private-subnet2b.cidr_block]
  }

  tags = {
    Name = "Orange-App-ALB-SG"
  }
}

resource "aws_security_group" "Orange-App-SG" {
  name        = "Orange-App-SG"
  description = "Security group for Orange App"
  vpc_id      = aws_vpc.orange.id

  ingress {
    description     = "HTTP from Orange-App-ALB"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.orange-app-alb.id]
  }

  ingress {
    description     = "SSH from BastionHost"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastionhost.id]
  }

  egress {
    description = "Outbound access for bootstrap and S3"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "Orange-App-SG"
  }
}

