output "s3_bucket_name" {
  description = "The name of the S3 bucket used for Terraform state."
  value       = var.bucket_name
}

output "dynamodb_table_name" {
  description = "The name of the DynamoDB table used for Terraform state locking."
  value       = var.dynamodb_table_name
}