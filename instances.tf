
resource "aws_instance" "orange-server" {
  ami           = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type


  tags = {
    Name = "Orange-Server"
  }
}

variable "my_public_ip" {
  description = "Your public IPv4 address for SSH access"
  default     = "82.12.150.69/32"
}