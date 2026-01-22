variable "aws_region" {
  description = "The AWS region to deploy resources in."
  type        = string
}

variable "environment" {
  description = "The deployment environment (e.g., dev, staging, prod)."
  type        = string
}

variable "vpc_cidr_block" {
  description = "The CIDR block for the VPC."
  type        = string
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets"
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets"
  type        = list(string)
}

variable "availability_zones" {
  description = "Availability zones for subnets"
  type        = list(string)
}

variable "instance_type" {
  description = "The type of EC2 instance to use."
  type        = string
}

variable "ami_id" {
  description = "The AMI ID for the EC2 instance."
  type        = string
}

variable "app_port" {
  description = "The port on which the application will run."
  type        = number
}

variable "db_port" {
  description = "The port for the database."
  type        = number
}

variable "db_engine" {
  description = "The database engine to use."
  type        = string
}

variable "engine_version" {
  description = "The version of the database engine."
  type        = string
}

variable "instance_class" {
  description = "The instance class for the RDS database."
  type        = string
}

variable "backup_retention_period" {
  description = "The backup retention period for RDS"
  type        = number
  default     = 7
}

variable "instance_count" {
  type        = number
  description = "Number of EC2 instances"
  default     = 1
}

variable "public_key" {
  type        = string
  description = "Public key for SSH access"
}

variable "allowed_ssh_cidr" {
  type        = string
  description = "CIDR block allowed for SSH access"
  default     = "0.0.0.0/0"
}
