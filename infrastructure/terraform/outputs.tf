output "master_public_ip" {
  description = "Public IP of PostgreSQL master"
  value       = aws_instance.postgresql_master.public_ip
}

output "master_private_ip" {
  description = "Private IP of PostgreSQL master"
  value       = aws_instance.postgresql_master.private_ip
}

output "slave_public_ip" {
  description = "Public IP of PostgreSQL slave"
  value       = aws_instance.postgresql_slave.public_ip
}

output "slave_private_ip" {
  description = "Private IP of PostgreSQL slave"
  value       = aws_instance.postgresql_slave.private_ip
}

output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "aws_region" {
  description = "AWS region"
  value       = var.aws_region
}
