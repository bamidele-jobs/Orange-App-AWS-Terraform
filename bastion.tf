
resource "aws_instance" "bastionhost" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.orange-public-subnet2a.id
  vpc_security_group_ids = [aws_security_group.bastionhost.id]

  associate_public_ip_address = true
  key_name                    = var.key_name

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
  }

  tags = {
    Name = "Orange-BastionHost"
  }
}
