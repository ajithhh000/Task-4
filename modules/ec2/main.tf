data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]  # Canonical (Ubuntu)

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}


# IAM Role for EC2 (for SSM Session Manager)
resource "aws_iam_role" "ec2" {
  name = "${var.project_name}-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name = "${var.project_name}-ec2-role"
  }
}

# Attach SSM Managed Instance Core policy
resource "aws_iam_role_policy_attachment" "ec2_ssm" {
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# IAM Instance Profile
resource "aws_iam_instance_profile" "ec2" {
  name = "${var.project_name}-ec2-profile"
  role = aws_iam_role.ec2.name

  tags = {
    Name = "${var.project_name}-ec2-profile"
  }
}

# User data script to run a simple web server on port 1337
locals {
  user_data = <<-EOF
              #!/bin/bash

              # Update package list
              apt update

              # Install prerequisites
              apt install -y ca-certificates curl gnupg

              # Set up Docker GPG key
              install -m 0755 -d /etc/apt/keyrings
              curl -fsSL https://download.docker.com/linux/ubuntu/gpg | \
                gpg --dearmor -o /etc/apt/keyrings/docker.gpg
              chmod a+r /etc/apt/keyrings/docker.gpg

              # Add Docker repository
              echo \
                "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
                https://download.docker.com/linux/ubuntu \
                $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
                tee /etc/apt/sources.list.d/docker.list > /dev/null

              # Update package list with Docker repo
              apt update

              # Install Docker and plugins
              apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

              # Add ubuntu user to docker group
              usermod -aG docker ubuntu

              # Create working directory
              mkdir -p /home/ubuntu/strapi
              cd /home/ubuntu/strapi

              # Create docker-compose.yml
              cat > docker-compose.yml <<'EOT'
              services:
                strapi:
                  image: vshadbolt/strapi:latest
                  container_name: strapi-app
                  restart: unless-stopped
                  ports:
                    - "1337:1337"
                  volumes:
                    - ./app:/srv/app
                  environment:
                    - DATABASE_CLIENT=sqlite
                    - DATABASE_FILENAME=.tmp/data.db
                    - NODE_ENV=development
                    - PROXY=true
                    - APP_URL=http://localhost:1337
                    - TRUST_PROXY=1
                  networks:
                    - strapi-network
              networks:
                strapi-network:
                  driver: bridge
              EOT

              # Set proper ownership
              chown -R ubuntu:ubuntu /home/ubuntu/strapi

              # Start the Docker Compose services
              docker compose up -d

              # Log completion
              echo "User data script completed at $(date)" >> /var/log/user-data.log

              EOF
}

# EC2 Instance
resource "aws_instance" "main" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [var.security_group_id]
  iam_instance_profile   = aws_iam_instance_profile.ec2.name
  
  user_data                   = local.user_data
  user_data_replace_on_change = true

  root_block_device {
    volume_size           = 30           # 30GB (default was 8GB)
    volume_type           = "gp3"        # gp3 = best performance/price
    encrypted             = true         # EBS encryption
    delete_on_termination = true         # Delete volume on EC2 termination
    tags = {
      Name = "${var.project_name}-root-volume"
    }
  }

  metadata_options {
    http_tokens   = "required"
    http_endpoint = "enabled"
  }

  tags = {
    Name = "${var.project_name}-ec2"
  }
}
