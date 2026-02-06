variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet ID for ALB"
  type        = list(string)
  validation {
    condition     = length(var.public_subnet_ids) >= 2
    error_message = "ALB requires at least 2 subnets in different Availability Zones."
  }
}

variable "security_group_id" {
  description = "Security group ID for ALB"
  type        = string
}

variable "ec2_instance_id" {
  description = "EC2 instance ID to attach to target group"
  type        = string
}

variable "project_name" {
  description = "Project name for resource tagging"
  type        = string
}
