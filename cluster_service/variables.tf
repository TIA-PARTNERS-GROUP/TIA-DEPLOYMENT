# AWS Configuration
variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "ap-southeast-2"
}

# ECS Configuration
variable "ecs_cluster_name" {
  description = "Name of the ECS cluster"
  type        = string
}

# Instance Configuration
variable "instance_type_type1" {
  description = "EC2 instance type for TIA-WEBSITE"
  type        = string
}

variable "instance_type_type2" {
  description = "EC2 instance type for smart-connect"
  type        = string
}

variable "instance_type_type3" {
  description = "EC2 instance type for TIA-LLM"
  type        = string
}

# Security and Networking
variable "security_group_id" {
  description = "Security group ID for EC2 instances"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID for EC2 instances"
  type        = string
}

# IAM Configuration
variable "iam_role_name" {
  description = "Name of the IAM role for ECS instances"
  type        = string
}

# Image Configuration
variable "tia_website_backend_image" {
  description = "Docker image for TIA website backend"
  type        = string
}

variable "tia_website_frontend_image" {
  description = "Docker image for TIA website frontend"
  type        = string
}

variable "tia_llm_image" {
  description = "Docker image for TIA LLM"
  type        = string
}