resource "aws_security_group" "ec2_sg" {
  name        = "app-sg"
  description = "Allow ALB only"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    security_groups = [var.alb_sg]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "app" {
  ami           = var.ami
  instance_type = var.instance_type
  subnet_id     = var.private_subnet
  security_groups = [aws_security_group.ec2_sg.id]
  key_name      = var.key_name

  user_data = <<-EOF
  #!/bin/bash
  sudo apt update -y
  sudo apt install nginx -y
  systemctl start nginx
  EOF
}
