output "db_endpoint" {
  value = aws_db_instance.rds.address
}

output "db_sg" {
  value = aws_security_group.db_sg.id
}
