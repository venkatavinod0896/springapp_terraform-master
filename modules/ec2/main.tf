############################################
# Security Group for VPC Endpoint
############################################

resource "aws_security_group" "vpc_endpoint_security_group" {
  name        = "${var.project_name}-vpc-endpoint-sg"
  vpc_id      = var.vpc_id
  description = "Security group for VPC Endpoints"

  # Allow ALB traffic (8080 backend communication)
  ingress {
    description     = "Allow ALB traffic"
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [var.alb_security_group_id]
  }

  # Allow HTTPS traffic
  ingress {
    description = "Allow HTTPS traffic"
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

  tags = {
    Name = "${var.project_name}-vpc-endpoint-sg"
  }
}

############################################
# VPC Endpoints
############################################

locals {
  endpoints = {
    ssm = {
      name = "ssm"
    }
    ssmmessages = {
      name = "ssmmessages"
    }
    ec2messages = {
      name = "ec2messages"
    }
  }
}

resource "aws_vpc_endpoint" "endpoints" {
  for_each = local.endpoints

  vpc_id            = var.vpc_id
  vpc_endpoint_type = "Interface"

  service_name = "com.amazonaws.${var.region}.${each.value.name}"

  security_group_ids = [
    aws_security_group.vpc_endpoint_security_group.id
  ]
}

############################################
# IAM Role for EC2
############################################

resource "aws_iam_role" "ec2_role" {
  name = "${var.project_name}-EC2-SSM-Role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

############################################
# Attach SSM Policy
############################################

resource "aws_iam_role_policy_attachment" "ec2_role_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  role       = aws_iam_role.ec2_role.name
}

############################################
# Instance Profile
############################################

resource "aws_iam_instance_profile" "ec2_instance_profile" {
  name = "${var.project_name}-EC2-SSM-Instance-Profile"

  role = aws_iam_role.ec2_role.name
}