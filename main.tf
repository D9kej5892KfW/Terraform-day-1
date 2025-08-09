# Terraform configuration for AWS EC2 instance
# This is a learning example showing basic EC2 deployment

terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# Configure the AWS Provider
provider "aws" {
  region = var.aws_region
}

# Data source to get the latest Amazon Linux 2 AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Data source to get default VPC
data "aws_vpc" "default" {
  default = true
}

# Data source to get default subnet
data "aws_subnet" "default" {
  vpc_id            = data.aws_vpc.default.id
  availability_zone = "${var.aws_region}a"
  default_for_az    = true
}

# Security group for EC2 instance
resource "aws_security_group" "web_sg" {
  name_prefix = "terraform-example-"
  description = "Security group for example EC2 instance"
  vpc_id      = data.aws_vpc.default.id

  # Allow SSH access
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow HTTP access
  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow HTTPS access
  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow all outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "terraform-example-sg"
    Environment = var.environment
    Project     = "terraform-learning"
  }
}

# Key pair for EC2 access (you'll need to create this in AWS Console first)
resource "aws_key_pair" "example_key" {
  key_name   = "terraform-example-key"
  public_key = var.public_key
}

# EC2 Instance
resource "aws_instance" "web_server" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  key_name              = aws_key_pair.example_key.key_name
  vpc_security_group_ids = [aws_security_group.web_sg.id]
  subnet_id             = data.aws_subnet.default.id

  # User data script to install and start Apache
  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install -y httpd
    systemctl start httpd
    systemctl enable httpd
    echo "<h1>Hello from Terraform!</h1>" > /var/www/html/index.html
    echo "<p>Instance ID: $(curl -s http://169.254.169.254/latest/meta-data/instance-id)</p>" >> /var/www/html/index.html
    echo "<p>Availability Zone: $(curl -s http://169.254.169.254/latest/meta-data/placement/availability-zone)</p>" >> /var/www/html/index.html
  EOF

  # Root block device configuration
  root_block_device {
    volume_type = "gp3"
    volume_size = 8
    encrypted   = true
    
    tags = {
      Name = "terraform-example-root-volume"
    }
  }

  tags = {
    Name        = "terraform-example-server"
    Environment = var.environment
    Project     = "terraform-learning"
    OS          = "Amazon Linux 2"
  }
}

# Elastic IP for the instance
resource "aws_eip" "web_server_eip" {
  instance = aws_instance.web_server.id
  domain   = "vpc"

  tags = {
    Name        = "terraform-example-eip"
    Environment = var.environment
  }

  # Ensure instance is created before EIP
  depends_on = [aws_instance.web_server]
}