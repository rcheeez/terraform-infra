variable "instance_type" {
  type        = string
  description = "Type of EC2 instance"
}

variable "ami_id" {
  type        = string
  description = "AMI ID for the EC2 instance"
}

variable "subnet_ids" {
  type        = list(string)
  description = "Subnet ID where the EC2 instance will be launched"
}

variable "security_group_id" {
  type        = string
  description = "Security group ID to associate with the EC2 instance"
}

variable "iam_instance_profile" {
  type        = string
  description = "IAM instance profile to associate with the EC2 instance"
}

variable "instance_count" {
  type        = number
  description = "Number of EC2 instances to launch"
  default     = 1
}

variable "user_data" {
  type        = string
  description = "User data script to configure the EC2 instance"
}

variable "root_volume_size" {
  type        = number
  description = "Size of root volume in GB"
  default     = 20
}

variable "root_volume_type" {
  type        = string
  description = "Type of root volume"
  default     = "gp3"
}
variable "key_name" {
  type        = string
  description = "Key pair name for SSH access"
}
