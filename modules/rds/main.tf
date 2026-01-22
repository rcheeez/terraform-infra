resource "random_password" "db_password" {
  length           = 16
  special          = true
}

resource "random_id" "secret_suffix" {
  byte_length = 4
}

resource "aws_secretsmanager_secret" "db_password" {
  name                    = "${var.db_identifier}-credentials-${random_id.secret_suffix.hex}"
  recovery_window_in_days = 0
  tags                    = var.tags
}

resource "aws_secretsmanager_secret_version" "db_password_version" {
  secret_id     = aws_secretsmanager_secret.db_password.id
  secret_string = jsonencode({
    username = var.db_username
    password = random_password.db_password.result
  })
}

resource "aws_db_subnet_group" "rds_subnet_group" {
  name       = "${var.db_identifier}-subnet-group"
  subnet_ids = var.subnet_ids
  tags       = merge(var.tags, { Name = "${var.db_identifier}-subnet-group" })
}

resource "aws_db_instance" "rds_instance" {
  identifier              = var.db_identifier
  
  engine                  = var.engine
  engine_version          = var.engine_version
  instance_class          = var.instance_class
  publicly_accessible     = false

  allocated_storage       = var.allocated_storage
  storage_encrypted       = true

  db_name                 = var.db_name
  username                = var.db_username
  password                = random_password.db_password.result

  db_subnet_group_name    = aws_db_subnet_group.rds_subnet_group.name
  vpc_security_group_ids  = [var.security_group_id]

  multi_az                = var.multi_az
  backup_retention_period = var.backup_retention_period
  skip_final_snapshot     = true
  delete_automated_backups = true

  tags = var.tags

  lifecycle {
    prevent_destroy = false
  }
}
