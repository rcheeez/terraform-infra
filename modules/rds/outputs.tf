output "db_endpoint" {
  description = "The RDS instance endpoint"
  value       = aws_db_instance.rds_instance.endpoint
}

output "db_port" {
  description = "The port on which the DB accepts connections"
  value       = aws_db_instance.rds_instance.port
}

output "db_instance_id" {
  description = "The RDS instance identifier"
  value       = aws_db_instance.rds_instance.id
}

output "secret_arn" {
    description = "The ARN of the Secrets Manager secret storing DB credentials"
    value       = aws_secretsmanager_secret.db_password.arn
}