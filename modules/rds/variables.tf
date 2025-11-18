variable "private_subnets" {
  description = "private subnets for RDS instance groups"
}

variable "vpc_id" {
  description = "VPC id for RDS instance"
}

variable "ec2_sg" {
  description = "security group for RDS instance group"
}

variable "db_user" {
  description = "database username"
}

variable "db_pass" {
  description = "database password"
}