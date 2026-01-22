resource "aws_key_pair" "bastion" {
  key_name   = "${var.environment}-bastion-key"
  public_key = var.public_key
}

resource "aws_instance" "bastion" {
  ami                         = var.ami_id
  instance_type              = var.instance_type
  key_name                   = aws_key_pair.bastion.key_name
  vpc_security_group_ids     = [var.security_group_id]
  subnet_id                  = var.subnet_id
  associate_public_ip_address = true
  source_dest_check          = false  # Required for VPN

  user_data_base64 = var.user_data

  tags = {
    Name = "${var.environment}-bastion-host"
    Type = "bastion"
  }
}
