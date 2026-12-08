#1 Create internet gateway for Orange App VPC 
resource "aws_internet_gateway" "orange-igw" {
  vpc_id = aws_vpc.orange.id

  tags = {
    Name = "orange-igw"
  }
}

#3 Create a Public Route Table
resource "aws_route_table" "orange-public-rt" {
  vpc_id = aws_vpc.orange.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.orange-igw.id
  }

  tags = {
    Name = "orange-public-rt"
  }
}
#4 Associate Public Subnet 2a with Public Route Table
resource "aws_route_table_association" "orange-public-subnet2a-association" {
  subnet_id      = aws_subnet.orange-public-subnet2a.id
  route_table_id = aws_route_table.orange-public-rt.id
}

#5 Associate Public Subnet 2b with Public Route Table
resource "aws_route_table_association" "orange-public-subnet2b-association" {
  subnet_id      = aws_subnet.orange-public-subnet2b.id
  route_table_id = aws_route_table.orange-public-rt.id
}
#6 NAT Gateway for Private Subnets
resource "aws_eip" "orange-natgw-eip" {
  domain = "vpc"

  tags = {
    Name = "orange-natgw-eip"
  }
}

#7 Create NAT Gateway in Public Subnet 2a
resource "aws_nat_gateway" "orange-nat-gateway" {
  allocation_id = aws_eip.orange-natgw-eip.id
  subnet_id     = aws_subnet.orange-public-subnet2a.id

  tags = {
    Name = "orange-nat-gateway"
  }
}

#8 Create a Orange Private Route Table
resource "aws_route_table" "orange-private-rt" {
  vpc_id = aws_vpc.orange.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.orange-nat-gateway.id
  }

  tags = {
    Name = "orange-private-rt"
  }
}

#9 Associate Orange Private Subnet 2a with Private Route Table
resource "aws_route_table_association" "orange-private-subnet2a-association" {
  subnet_id      = aws_subnet.orange-private-subnet2a.id
  route_table_id = aws_route_table.orange-private-rt.id
}
#10 Associate Orange Private Subnet 2b with Private Route Table
resource "aws_route_table_association" "orange-private-subnet2b-association" {
  subnet_id      = aws_subnet.orange-private-subnet2b.id
  route_table_id = aws_route_table.orange-private-rt.id
}
