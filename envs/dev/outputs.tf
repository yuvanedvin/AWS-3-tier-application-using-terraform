output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc.vpc_id
}

output "public_subnets" {
  description = "Public subnet IDs"
  value       = module.vpc.public_subnets
}

output "private_subnets" {
  description = "Private subnet IDs"
  value       = module.vpc.private_subnets
}

output "aws_region" {
  description = "AWS Region used"
  value       = data.aws_region.current.name
}

output "ec2_instance_id" {
  value = module.ec2.instance_id
}

output "ec2_private_ip" {
  value = module.ec2.private_ip
}

output "alb_dns_name" {
  value = module.alb.alb_dns
}

output "rds_endpoint" {
  value = module.rds.db_endpoint
}

