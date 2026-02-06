terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# VPC Module
module "vpc" {
  source = "./modules/vpc"

  vpc_cidr             = var.vpc_cidr
  public_subnet_1_cidr = var.public_subnet_1_cidr
  public_subnet_2_cidr = var.public_subnet_2_cidr
  private_subnet_cidr  = var.private_subnet_cidr
  availability_zone_1  = var.availability_zone_1
  availability_zone_2  = var.availability_zone_2
  project_name         = var.project_name
}

# Security Groups Module
module "security" {
  source = "./modules/security"

  vpc_id       = module.vpc.vpc_id
  project_name = var.project_name
}

# EC2 Module
module "ec2" {
  source = "./modules/ec2"

  subnet_id         = module.vpc.private_subnet_id
  security_group_id = module.security.ec2_security_group_id
  instance_type     = var.instance_type
  project_name      = var.project_name
}

# ALB Module
module "alb" {
  source = "./modules/alb"

  vpc_id             = module.vpc.vpc_id
  public_subnet_ids  = module.vpc.public_subnet_ids  # ✅ Now passes list of 2 subnets
  security_group_id  = module.security.alb_security_group_id
  ec2_instance_id    = module.ec2.instance_id
  project_name       = var.project_name
}
