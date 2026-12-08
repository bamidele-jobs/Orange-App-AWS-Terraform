#Orange app VPC ID
output "vpc_id" {
  description = "Orange VPC ID"
  value       = aws_vpc.orange.id
}

# Public Subnet IDs
output "public_subnet_ids" {
  description = "IDs of the Orange public subnets"

  value = [
    aws_subnet.orange-public-subnet2a.id,
    aws_subnet.orange-public-subnet2b.id
  ]
}

# Private Subnet IDs
output "private_app_subnet_ids" {
  description = "IDs of the Orange private subnets"
  value = [
    aws_subnet.orange-private-subnet2a.id,
    aws_subnet.orange-private-subnet2b.id
  ]
}

output "alb_dns_name" {
  description = "Public DNS name of the ALB"
  value       = aws_lb.orange.dns_name
}

output "orange_app_url" {
  description = "Orange App public URL"
  value       = "http://${aws_lb.orange.dns_name}"
}

output "bastion_public_ip" {
  description = "Public IP address of the bastion host"
  value       = aws_instance.bastionhost.public_ip
}

output "nat_gateway_elastic_ip" {
  description = "Elastic IP address of the NAT gateway"
  value       = aws_eip.orange-natgw-eip.public_ip
}
