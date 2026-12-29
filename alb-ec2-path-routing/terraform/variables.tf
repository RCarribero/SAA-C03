variable "project_name" {
  type        = string
  description = "Short identifier used to prefix AWS resource names and tags."
  default     = "alb-ec2-routing"

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.project_name))
    error_message = "project_name must contain only lowercase letters, numbers, and hyphens."
  }
}

variable "environment" {
  type        = string
  description = "Deployment environment label (dev, staging, prod)."
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "aws_region" {
  type        = string
  description = "Target European AWS region. The ALB automatically spans all available AZs in this region."
  default     = "eu-west-1"

  validation {
    condition     = startswith(var.aws_region, "eu-")
    error_message = "aws_region must be a European AWS region (e.g., eu-west-1, eu-central-1, eu-west-3)."
  }
}

variable "vpc_cidr" {
  type        = string
  description = "IPv4 CIDR block for the VPC."
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block."
  }
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type for backend web servers."
  default     = "t3.micro"

  validation {
    condition     = can(regex("^(t3|t3a|t4g|m6i|c6i)\\.", var.instance_type))
    error_message = "instance_type must be a valid modern EC2 instance family (t3, t3a, t4g, m6i, or c6i)."
  }
}

variable "instance_count" {
  type        = number
  description = "Number of keyless EC2 instances registered behind the ALB."
  default     = 2

  validation {
    condition     = var.instance_count >= 2 && var.instance_count <= 6
    error_message = "instance_count must be between 2 and 6 for high availability and cost control."
  }
}

variable "enable_deletion_protection" {
  type        = bool
  description = "Protect the ALB against accidental deletion. Keep false for ephemeral demos."
  default     = false
}

variable "custom_404_html" {
  type        = string
  description = "Custom HTML body returned by the ALB for /error and /error/* requests."
  default     = "<!DOCTYPE html><html lang=\"en\"><head><meta charset=\"UTF-8\"><title>404 Not Found</title></head><body style=\"font-family:system-ui,sans-serif;text-align:center;margin-top:4rem;\"><h1>404 &mdash; Resource Not Found</h1><p>This path is blocked at the Application Load Balancer.</p></body></html>"
}
