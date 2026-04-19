############################
# EC2 Instances Public IPs
############################
output "bastion1_public_ip" {
  description = "Public IP of Bastion Instance 1"
  value       = aws_instance.bastion1.public_ip
}

output "bastion2_public_ip" {
  description = "Public IP of Bastion Instance 2"
  value       = aws_instance.bastion2.public_ip
}

output "frontend1_public_ip" {
  description = "Public IP of Frontend Instance 1"
  value       = aws_instance.frontend1.public_ip
}

output "frontend2_public_ip" {
  description = "Public IP of Frontend Instance 2"
  value       = aws_instance.frontend2.public_ip
}

output "backend1_public_ip" {
  description = "Public IP of Backend Instance 1"
  value       = aws_instance.backend1.public_ip
}

############################
# ALB Information
############################
output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = aws_lb.alb.dns_name
}

############################
# RDS Information
############################
output "rds_endpoint" {
  description = "Endpoint of the RDS MySQL Instance"
  value       = aws_db_instance.mysql.endpoint
}

output "rds_port" {
  description = "Port of the RDS MySQL Instance"
  value       = aws_db_instance.mysql.port
}

output "rds_instance_id" {
  description = "Instance ID of the RDS MySQL Instance"
  value       = aws_db_instance.mysql.id
}

############################
# VPC & Subnet Information
############################
output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.dev_vpc.id
}

output "public_subnet_a_id" {
  description = "ID of Public Subnet A"
  value       = aws_subnet.public_a.id
}

output "public_subnet_b_id" {
  description = "ID of Public Subnet B"
  value       = aws_subnet.public_b.id
}

output "frontend_subnet_a_id" {
  description = "ID of Frontend Subnet A"
  value       = aws_subnet.frontend_a.id
}

output "frontend_subnet_b_id" {
  description = "ID of Frontend Subnet B"
  value       = aws_subnet.frontend_b.id
}

output "backend_subnet_a_id" {
  description = "ID of Backend Subnet A"
  value       = aws_subnet.backend_a.id
}

output "backend_subnet_b_id" {
  description = "ID of Backend Subnet B"
  value       = aws_subnet.backend_b.id
}

output "rds_subnet_a_id" {
  description = "ID of RDS Subnet A"
  value       = aws_subnet.rds_a.id
}

output "rds_subnet_b_id" {
  description = "ID of RDS Subnet B"
  value       = aws_subnet.rds_b.id
}