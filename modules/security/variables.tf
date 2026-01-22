variable "vpc_id" {
    description = "The ID of the VPC where security resources will be created"
    type        = string
}

variable "app_port" {
    description = "The application port to allow inbound traffic"
    type        = number
    default    = 80
}

variable "db_port" {
    description = "The database port to allow inbound traffic"
    type        = number
    default    = 3306
}
variable "allowed_ssh_cidr" {
  type        = string
  description = "CIDR block allowed for SSH access to bastion host"
  default     = "0.0.0.0/0"
}
