variable "role_name" {
  description = "The name of the IAM role."
  type        = string
}

variable "s3_bucket_arn" {
  description = "The ARN of the S3 bucket to which the IAM role will have access."
  type        = string
}

variable "secret_arn" {
  description = "The ARN of the secret in AWS Secrets Manager."
  type        = string
}