terraform {
  backend "s3" {
    bucket         = "terraform-state-bucket-07012026"
    key            = "envs/dev/terraform.tfstate"
    region         = "ap-south-1"
    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}
