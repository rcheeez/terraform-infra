variable "environment" {
  type        = string
  description = "Environment name"
}

variable "ami_id" {
  type        = string
  description = "AMI ID for bastion host"
}

variable "instance_type" {
  type        = string
  description = "Instance type for bastion host"
  default     = "t3.micro"
}

variable "public_key" {
  type        = string
  description = "Public key for SSH access"
}

variable "subnet_id" {
  type        = string
  description = "Public subnet ID for bastion host"
}

variable "security_group_id" {
  type        = string
  description = "Security group ID for bastion host"
}

variable "user_data" {
  type        = string
  description = "User data script for bastion host"
  default     = ""
}
