variable "aws_region" {
  description = "AWS region for the telecom monitoring project"
  type        = string
  default     = "eu-north-1"
}

variable "vpc_id" {
  description = "Existing AWS VPC ID"
  type        = string
  default     = "vpc-09f179810ebf58e9e"
}

variable "private_subnet_cidr" {
  description = "CIDR range for the new private subnet"
  type        = string
  default     = "10.0.2.0/24"
}

variable "availability_zone" {
  description = "AWS availability zone"
  type        = string
  default     = "eu-north-1a"
}



variable "alarm_email" {
  description = "Email address for CloudWatch alarm notifications (optional)"
  type        = string
  default     = ""
}
