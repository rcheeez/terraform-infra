output "bastion_public_ip" {
  description = "Public IP of bastion host"
  value       = module.bastion.bastion_public_ip
}

output "bastion_private_ip" {
  description = "Private IP of bastion host"
  value       = module.bastion.bastion_private_ip
}

output "app_private_ips" {
  description = "Private IPs of application servers"
  value       = module.ec2.private_ips
}

output "rds_endpoint" {
  description = "RDS endpoint"
  value       = module.rds.db_endpoint
}

output "s3_bucket_name" {
  description = "S3 bucket name"
  value       = module.s3.bucket_name
}

output "ssh_command" {
  description = "SSH command to connect to bastion host"
  value       = "ssh -i ~/.ssh/your-key.pem ec2-user@${module.bastion.bastion_public_ip}"
}

output "ssh_to_app_command" {
  description = "SSH command to connect to app servers via bastion"
  value       = [for ip in module.ec2.private_ips : "ssh -i ~/.ssh/your-key.pem -J ec2-user@${module.bastion.bastion_public_ip} ec2-user@${ip}"]
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = module.alb.alb_dns_name
}

output "website_url" {
  description = "URL to access the website"
  value       = "http://${module.alb.alb_dns_name}"
}
