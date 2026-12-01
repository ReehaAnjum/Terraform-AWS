# Terraform Configuration
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

# AWS Provider Configuration
provider "aws" {
  region = "ap-south-1"
}

# Get the default VPC
data "aws_vpc" "default" {
  default = true
}

# Get the latest Amazon Linux 2023 AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Create Security Group
resource "aws_security_group" "ec2_sg" {
  name        = "terraform-ec2-security-group"
  description = "Security group for Terraform EC2 instance"
  vpc_id      = data.aws_vpc.default.id

  # Allow outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "Terraform-EC2-SG"
  }
}

# Create EC2 Instance
resource "aws_instance" "my_ec2" {
  ami           = data.aws_ami.amazon_linux.id
  instance_type = "t3.micro"

  vpc_security_group_ids = [
    aws_security_group.ec2_sg.id
  ]

  associate_public_ip_address = true

  tags = {
    Name        = "Terraform-EC2-Instance"
    Environment = "Learning"
    ManagedBy   = "Terraform"
  }
}

# Output EC2 Instance ID
output "instance_id" {
  value = aws_instance.my_ec2.id
}

# Output Public IP
output "public_ip" {
  value = aws_instance.my_ec2.public_ip
}

# Output AMI ID
output "ami_id" {
  value = data.aws_ami.amazon_linux.id
}