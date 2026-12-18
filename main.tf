
terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

provider "aws" {
  region = "ap-southeast-2"
}

variable "my_ip" {
  description = "Your public IP address in CIDR format"
  type        = string
}

resource "aws_security_group" "boutique_sg" {
  name        = "terraform-boutique-sg"
  description = "Security group for Scenario 2"
  vpc_id      = "vpc-0ff1fa57a129279b8"

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  ingress {
    description = "Online Boutique website"
    from_port   = 30080
    to_port     = 30080
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "boutique" {
  ami                         = "ami-086edc449e231b99d"
  instance_type               = "m7i-flex.large"
  key_name                    = "online-boutique-key"
  subnet_id                   = "subnet-0367e7d136578c27e"
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.boutique_sg.id]

  root_block_device {
    volume_size = 30
    volume_type = "gp3"
    encrypted   = true
  }

  user_data = <<-EOF
    #!/bin/bash
    apt-get update
    apt-get install -y git curl
    curl -sfL https://get.k3s.io -o /tmp/install-k3s.sh
    sh /tmp/install-k3s.sh
  EOF

  tags = {
    Name     = "online-boutique-terraform"
    Scenario = "2"
  }
}

output "public_ip" {
  value = aws_instance.boutique.public_ip
}

