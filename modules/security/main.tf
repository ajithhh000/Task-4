# ALB Security Group
resource "aws_security_group" "alb" {
  name        = "${var.project_name}-alb-sg"
  description = "Security group for Application Load Balancer"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.project_name}-alb-sg"
  }
}

# ALB Inbound Rule - Allow HTTP from anywhere
resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id
  description       = "Allow HTTP traffic from anywhere"
  
  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 80
  to_port     = 80
  ip_protocol = "tcp"
}

# ALB Outbound Rule - Allow traffic to EC2 on port 1337
resource "aws_vpc_security_group_egress_rule" "alb_to_ec2" {
  security_group_id = aws_security_group.alb.id
  description       = "Allow traffic to EC2 instances on port 1337"
  
  referenced_security_group_id = aws_security_group.ec2.id
  from_port                    = 1337
  to_port                      = 1337
  ip_protocol                  = "tcp"
}

# EC2 Security Group
resource "aws_security_group" "ec2" {
  name        = "${var.project_name}-ec2-sg"
  description = "Security group for EC2 instances"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.project_name}-ec2-sg"
  }
}

# EC2 Inbound Rule - SSH from anywhere
resource "aws_vpc_security_group_ingress_rule" "ec2_ssh" {
  security_group_id = aws_security_group.ec2.id
  description       = "Allow SSH traffic from anywhere"
  
  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"
}

# EC2 Inbound Rule - Port 1337 from ALB only
resource "aws_vpc_security_group_ingress_rule" "ec2_app" {
  security_group_id = aws_security_group.ec2.id
  description       = "Allow traffic from ALB on port 1337"
  
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = 1337
  to_port                      = 1337
  ip_protocol                  = "tcp"
}

# EC2 Outbound Rule - Allow all traffic (required for NAT access)
resource "aws_vpc_security_group_egress_rule" "ec2_all" {
  security_group_id = aws_security_group.ec2.id
  description       = "Allow all outbound traffic"
  
  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"
}
