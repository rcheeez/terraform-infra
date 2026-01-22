output "iam_role_name" {
  description = "IAM role name for EC2"
  value       = aws_iam_role.app_role.name
}

output "ec2_instance_profile_name" {
  description = "IAM instance profile name for EC2"
  value       = aws_iam_instance_profile.ec2_profile.name
}
