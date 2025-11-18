provider "aws"{
  region = "us-east-1"
}

terraform {
  backend "s3" {
    bucket         = "terraform-project1-statefile"
    key            = "3tier/dev/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-project1-lock"
    encrypt        = true
  }
}

data "aws_region" "current" {}

module "vpc" {
  source           = "../../modules/vpc"
  vpc_cidr         = "10.0.0.0/16"                      # example VPC CIDR
  public_subnets   = ["10.0.1.0/24", "10.0.2.0/24"]     # example subnets    
  private_subnets  = ["10.0.3.0/24", "10.0.4.0/24"]
  azs              = ["us-east-1a", "us-east-1b"]
}

module "alb" {
  source         = "../../modules/alb"
  vpc_id         = module.vpc.vpc_id
  public_subnets = module.vpc.public_subnets
}

module "ec2" {
  source         = "../../modules/ec2"
  vpc_id         = module.vpc.vpc_id
  private_subnet = module.vpc.private_subnets[0]
  alb_sg         = module.alb.alb_sg
  ami            = "ami-0c02fb55956c7d316"             # AMI ID
  instance_type  = "t3.micro"                          # instance type     
  key_name       = "terraform-key"                     # key file 
}

module "rds" {
  source          = "../../modules/rds"
  vpc_id          = module.vpc.vpc_id
  private_subnets = module.vpc.private_subnets
  ec2_sg          = module.ec2.ec2_sg
  db_user         = ""                                # DB username
  db_pass         = ""                                # DB password  
}
