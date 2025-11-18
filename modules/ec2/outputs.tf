output "instance_id" {
  value = aws_instance.app.id
}

output "private_ip" {
  value = aws_instance.app.private_ip
}

output "ec2_sg" {
  value = aws_security_group.ec2_sg.id
}
