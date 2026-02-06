variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
}

variable "public_subnet_1_cidr" {
  description = "CIDR block for public subnet 1"
  type        = string
}

variable "public_subnet_2_cidr" {
  description = "CIDR block for public subnet 2"
  type        = string
}

variable "private_subnet_cidr" {
  description = "CIDR block for private subnet"
  type        = string
}

variable "availability_zone_1" {
  description = "First availability zone"
  type        = string
}

variable "availability_zone_2" {
  description = "Second availability zone (must be different from first)"
  type        = string
  
  validation {
    condition     = var.availability_zone_2 != var.availability_zone_1
    error_message = "availability_zone_2 must be different from availability_zone_1 for ALB high availability."
  }
}

variable "project_name" {
  description = "Project name for resource tagging"
  type        = string
}