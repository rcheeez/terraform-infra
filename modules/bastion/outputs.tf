output "bastion_public_ip" {
  value = aws_instance.bastion.public_ip
}

output "bastion_private_ip" {
  value = aws_instance.bastion.private_ip
}

output "key_pair_name" {
  value = aws_key_pair.bastion.key_name
}
