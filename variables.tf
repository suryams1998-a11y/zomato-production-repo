variable "aws_region" {
  type        = string
  description = "My AWS region name"
  default     = "us-east-2"
}

variable "project_name" {
  type        = string
  description = "My project name"
  default     = "zomato"
}

variable "project_environment" {
  type        = string
  description = "My project environment"
  default     = "production"
}

variable "ami_id" {
  type        = string
  description = "My instance AMI ID"
  default     = "ami-077b630ef539aa0b5"
}

variable "instance_type" {
  type        = string
  description = "My instance type"
  default     = "t2.micro"
}

locals {
  tags = {
    Name = "${var.project_name}-${var.project_environment}-webserver"
  }
}


variable "domain_name" {
  type        = string
  description = "My route53 Domain Name"
  default     = "gayathris.shop"
}

variable "webserver_hostname" {
  type        = string
  description = "My webserver hostname"
  default     = "terraform"
}

