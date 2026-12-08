variable "aws_region" {
  description = "deployment region"
  default     = "eu-west-2"
}

variable "instance_type" {
  description = "EC2 instance type for Orange Application Servers"
  default     = "t2.micro"
}
variable "key_name" {
  description = "AWS EC2 Key Pair for Orange servers"
  default     = "orange-keypair"
}

variable "project_name" {
  description = "My Project Name"
  default     = "orange App"
}

#1 Orange App VPC 
resource "aws_vpc" "orange" {
  cidr_block           = "10.0.0.0/16"
  instance_tenancy     = "default"
  enable_dns_hostnames = "true"
  enable_dns_support   = "true"

  tags = {
    Name = "Orange-App-VPC"
  }
}

#Create a Public Subnets

#public Subnet 2a 
resource "aws_subnet" "orange-public-subnet2a" {
  vpc_id                  = aws_vpc.orange.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "eu-west-2a"
  map_public_ip_on_launch = true

  tags = {
    Name = "orange-public-subnet2a"
  }
}

#public Subnet 2b 
resource "aws_subnet" "orange-public-subnet2b" {
  vpc_id                  = aws_vpc.orange.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "eu-west-2b"
  map_public_ip_on_launch = true

  tags = {
    Name = "orange-public-subnet2b"
  }
}

#Create a Private Subnets

#private Subnet 2a
resource "aws_subnet" "orange-private-subnet2a" {
  vpc_id            = aws_vpc.orange.id
  cidr_block        = "10.0.3.0/24"
  availability_zone = "eu-west-2a"


  tags = {
    Name = "orange-private-subnet2a"
  }
}

#private Subnet 2b
resource "aws_subnet" "orange-private-subnet2b" {
  vpc_id            = aws_vpc.orange.id
  cidr_block        = "10.0.4.0/24"
  availability_zone = "eu-west-2b"

  tags = {
    Name = "orange-private-subnet2b"
  }
}






