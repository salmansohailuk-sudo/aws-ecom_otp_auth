terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

############################
# AMI (Amazon Linux 2)
############################
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

############################
# KEY PAIR
############################
resource "tls_private_key" "dev_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "dev_key" {
  key_name   = "dev-key"
  public_key = tls_private_key.dev_key.public_key_openssh
}

resource "local_file" "private_key" {
  content  = tls_private_key.dev_key.private_key_pem
  filename = "dev-key.pem"
}

############################
# VPC
############################
resource "aws_vpc" "dev_vpc" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "dev-vpc"
  }
}

############################
# INTERNET GATEWAY
############################
resource "aws_internet_gateway" "dev_igw" {
  vpc_id = aws_vpc.dev_vpc.id

  tags = {
    Name = "dev-igw"
  }
}

############################
# SUBNETS
############################

# Public Subnets
resource "aws_subnet" "public_a" {
  vpc_id                  = aws_vpc.dev_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true

  tags = { Name = "dev-public-a" }
}

resource "aws_subnet" "public_b" {
  vpc_id                  = aws_vpc.dev_vpc.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = true

  tags = { Name = "dev-public-b" }
}

# Frontend Subnets
resource "aws_subnet" "frontend_a" {
  vpc_id            = aws_vpc.dev_vpc.id
  cidr_block        = "10.0.3.0/24"
  availability_zone = "us-east-1a"

  tags = { Name = "dev-frontend-a" }
}

resource "aws_subnet" "frontend_b" {
  vpc_id            = aws_vpc.dev_vpc.id
  cidr_block        = "10.0.4.0/24"
  availability_zone = "us-east-1b"

  tags = { Name = "dev-frontend-b" }
}

# Backend Subnets
resource "aws_subnet" "backend_a" {
  vpc_id            = aws_vpc.dev_vpc.id
  cidr_block        = "10.0.5.0/24"
  availability_zone = "us-east-1a"

  tags = { Name = "dev-backend-a" }
}

resource "aws_subnet" "backend_b" {
  vpc_id            = aws_vpc.dev_vpc.id
  cidr_block        = "10.0.6.0/24"
  availability_zone = "us-east-1b"

  tags = { Name = "dev-backend-b" }
}

# RDS Subnets
resource "aws_subnet" "rds_a" {
  vpc_id            = aws_vpc.dev_vpc.id
  cidr_block        = "10.0.7.0/24"
  availability_zone = "us-east-1a"

  tags = { Name = "dev-rds-a" }
}

resource "aws_subnet" "rds_b" {
  vpc_id            = aws_vpc.dev_vpc.id
  cidr_block        = "10.0.8.0/24"
  availability_zone = "us-east-1b"

  tags = { Name = "dev-rds-b" }
}

############################
# NAT GATEWAY
############################
resource "aws_eip" "nat_eip" {
  domain = "vpc"

  tags = {
    Name = "dev-nat-eip"
  }
}

resource "aws_nat_gateway" "dev_nat" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.public_a.id

  tags = {
    Name = "dev-nat-gateway"
  }
}

############################
# ROUTE TABLES
############################

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.dev_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.dev_igw.id
  }

  tags = {
    Name = "dev-public-rt"
  }
}

resource "aws_route_table" "private_rt" {
  vpc_id = aws_vpc.dev_vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.dev_nat.id
  }

  tags = {
    Name = "dev-private-rt"
  }
}

############################
# ROUTE TABLE ASSOCIATIONS
############################

# Public Subnets
resource "aws_route_table_association" "public_a" {
  subnet_id      = aws_subnet.public_a.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "public_b" {
  subnet_id      = aws_subnet.public_b.id
  route_table_id = aws_route_table.public_rt.id
}

# Frontend Subnets
resource "aws_route_table_association" "frontend_a" {
  subnet_id      = aws_subnet.frontend_a.id
  route_table_id = aws_route_table.private_rt.id
}

resource "aws_route_table_association" "frontend_b" {
  subnet_id      = aws_subnet.frontend_b.id
  route_table_id = aws_route_table.private_rt.id
}

# Backend Subnets
resource "aws_route_table_association" "backend_a" {
  subnet_id      = aws_subnet.backend_a.id
  route_table_id = aws_route_table.private_rt.id
}

resource "aws_route_table_association" "backend_b" {
  subnet_id      = aws_subnet.backend_b.id
  route_table_id = aws_route_table.private_rt.id
}

############################
# SECURITY GROUPS
############################

resource "aws_security_group" "bastion_sg" {
  name   = "dev-bastion-sg"
  vpc_id = aws_vpc.dev_vpc.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "alb_sg" {
  name   = "dev-alb-sg"
  vpc_id = aws_vpc.dev_vpc.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "frontend_sg" {
  name   = "dev-frontend-sg"
  vpc_id = aws_vpc.dev_vpc.id

  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }

  ingress {
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "backend_sg" {
  name   = "dev-backend-sg"
  vpc_id = aws_vpc.dev_vpc.id

  ingress {
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion_sg.id]
  }

  ingress {
    from_port       = 5000
    to_port         = 5000
    protocol        = "tcp"
    security_groups = [aws_security_group.frontend_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "rds_sg" {
  name   = "dev-rds-sg"
  vpc_id = aws_vpc.dev_vpc.id

  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.backend_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

############################
# EC2 INSTANCES
############################

resource "aws_instance" "bastion1" {
  ami                    = "ami-098e39bafa7e7303d"
  instance_type          = "t2.micro"
  subnet_id              = aws_subnet.public_a.id
  key_name               = aws_key_pair.dev_key.key_name
  vpc_security_group_ids = [aws_security_group.bastion_sg.id]

  tags = { Name = "dev-bastion-1" }
}

resource "aws_instance" "bastion2" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t2.micro"
  subnet_id              = aws_subnet.public_b.id
  key_name               = aws_key_pair.dev_key.key_name
  vpc_security_group_ids = [aws_security_group.bastion_sg.id]

  tags = { Name = "dev-bastion-2" }
}

resource "aws_instance" "frontend1" {
  ami                    = "ami-098e39bafa7e7303d"
  instance_type          = "t2.micro"
  subnet_id              = aws_subnet.frontend_a.id
  key_name               = aws_key_pair.dev_key.key_name
  vpc_security_group_ids = [aws_security_group.frontend_sg.id]

  tags = { Name = "dev-frontend-1" }
}

resource "aws_instance" "frontend2" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t2.micro"
  subnet_id              = aws_subnet.frontend_b.id
  key_name               = aws_key_pair.dev_key.key_name
  vpc_security_group_ids = [aws_security_group.frontend_sg.id]

  tags = { Name = "dev-frontend-2" }
}

resource "aws_instance" "backend1" {
  ami                    = "ami-098e39bafa7e7303d"
  instance_type          = "t2.micro"
  subnet_id              = aws_subnet.backend_a.id
  key_name               = aws_key_pair.dev_key.key_name
  vpc_security_group_ids = [aws_security_group.backend_sg.id]

  tags = { Name = "dev-backend-1" }
}

############################
# ALB
############################
resource "aws_lb" "alb" {
  name               = "dev-alb"
  load_balancer_type = "application"

  subnets = [
    aws_subnet.public_a.id,
    aws_subnet.public_b.id
  ]

  security_groups = [aws_security_group.alb_sg.id]

  tags = { Name = "dev-alb" }
}

resource "aws_lb_target_group" "tg" {
  name     = "dev-frontend-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.dev_vpc.id
}

resource "aws_lb_target_group_attachment" "f1" {
  target_group_arn = aws_lb_target_group.tg.arn
  target_id        = aws_instance.frontend1.id
  port             = 80
}

resource "aws_lb_target_group_attachment" "f2" {
  target_group_arn = aws_lb_target_group.tg.arn
  target_id        = aws_instance.frontend2.id
  port             = 80
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.alb.arn
  port              = 80

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tg.arn
  }
}

############################
# RDS (MySQL)
############################
resource "aws_db_subnet_group" "dbsubnet" {
  name = "dev-db-subnet-group"

  subnet_ids = [
    aws_subnet.rds_a.id,
    aws_subnet.rds_b.id
  ]

  tags = {
    Name = "dev-db-subnet-group"
  }
}

resource "aws_db_parameter_group" "mysql" {
  family = "mysql8.0"

#  parameter {
#    name  = "default_authentication_plugin"
#    value = "mysql_native_password"
#  }
}



resource "aws_db_instance" "mysql" {
  identifier        = "dev-mysql"
  engine            = "mysql"
  engine_version    = "8.0" # Ensure you're using version 8.0
  instance_class    = "db.t3.micro"
  allocated_storage = 20
  db_subnet_group_name = aws_db_subnet_group.dbsubnet.name
  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  parameter_group_name = aws_db_parameter_group.mysql.name  # Use the correct parameter group
  skip_final_snapshot = true

  username = "admin"
  password = "Cloud123"

  tags = {
    Name = "dev-mysql"
  }
}