🚀 Terraform AWS 3-Tier Architecture (Modular + Remote Backend)

This repository contains a production-grade Terraform project that deploys a complete 3-Tier architecture on AWS using fully reusable modules and a remote backend.

The architecture includes:

Networking Layer (VPC, subnets, NAT, routing)

Application Layer (ALB + EC2 private)

Database Layer (RDS MySQL private)

Remote backend using S3 + DynamoDB

The project is split into two Terraform configurations:

backend/ → Creates S3 bucket + DynamoDB table

envs/dev/ → Deploys the actual AWS 3-tier infrastructure

📁 Project Structure
project/
├── backend/                  # Terraform backend bootstrap project
│   └── main.tf
│   
│
├── modules/                  # Reusable Terraform modules
│   ├── vpc/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── alb/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── ec2/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   └── rds/
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
│
└── envs/
    └── dev/                  # Dev environment root Terraform config
        ├── main.tf
        ├── variables.tf
        └── outputs.tf
        
🏗️ Overview of the Architecture

This Terraform configuration deploys the following AWS resources:

🌐 Tier 1 – VPC & Networking Layer

VPC (CIDR: 10.0.0.0/16)

2 Public Subnets (Multi-AZ)

2 Private Subnets (Multi-AZ)

Internet Gateway

NAT Gateway (for private EC2 outbound access)

Public + Private Route Tables

⚙️ Tier 2 – Application Layer

Application Load Balancer (ALB)

ALB Security Group (HTTP :80)

Target Group + Listener

EC2 instance running Nginx in private subnet

EC2 Security Group allowing ALB → EC2 traffic only

🗄️ Tier 3 – Database Layer

RDS MySQL instance (db.t3.micro)

Multi-AZ RDS subnet group from private subnets

RDS Security Group allowing EC2 → DB traffic only

🧩 Remote Backend (State Management)

A separate Terraform project (backend/) creates:

S3 bucket → stores Terraform state

DynamoDB table → enables state locking

Root project then uses:

terraform {
  backend "s3" {
    bucket         = "terraform-project1-statefile"
    key            = "3tier/dev/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-project1-lock"
    encrypt        = true
  }
}

🖼️ High-Level Architecture Diagram
                 ┌──────────────────────────┐
                 │      Internet User        │
                 └─────────────┬────────────┘
                               │
                        HTTP   │
                               ▼
                  ┌──────────────────────┐
                  │  Application Load    │
                  │      Balancer        │
                  └──────────┬───────────┘
                             │
                             ▼
                   ┌───────────────────┐
                   │  EC2 (Private)    │
                   │  NGINX Web App    │
                   └──────────┬────────┘
                              │
                       3306   │
                              ▼
                   ┌───────────────────┐
                   │    RDS MySQL      │
                   └───────────────────┘

🛠️ How to Deploy This Project
1️⃣ Step 1 — Create Backend Infrastructure (S3 + DynamoDB)
cd backend
terraform init
terraform apply


This prepares your remote backend.

2️⃣ Step 2 — Deploy Main Infrastructure
cd ../envs/dev
terraform init
terraform validate
terraform plan
terraform apply


Terraform will now:

✔ Connect to your S3 backend
✔ Lock state using DynamoDB
✔ Deploy full 3-tier architecture

🏁 Useful Terraform Commands
Purpose	Command
Initialize project	terraform init
Validate syntax	terraform validate
Preview changes	terraform plan
Apply infrastructure	terraform apply
Destroy resources	terraform destroy
Show outputs	terraform output
📤 Outputs Displayed After Deployment

The root outputs.tf gives:
- VPC ID
- Public Subnet IDs
- Private Subnet IDs
- EC2 Private IP
- ALB DNS name
- RDS Endpoint
- AWS Region

Example:

vpc_id = "vpc-0afc123456abcd"
ec2_private_ip = "10.0.3.45"
alb_dns_name = "app-alb-123456.us-east-1.elb.amazonaws.com"
rds_endpoint = "mydb.abc123.us-east-1.rds.amazonaws.com"

🧩 Module Responsibilities
✔ VPC Module

Creates VPC, subnets, IGW, NAT, routes

Outputs subnet IDs + VPC ID

✔ ALB Module

Creates ALB, listener, target group

Outputs ALB DNS + ALB security group

✔ EC2 Module

Launches NGINX instance

Outputs private IP + security group

✔ RDS Module

Creates private MySQL instance

Outputs database endpoint

🎯 Key Best Practices Used

- Remote backend with state locking
- Modular Terraform design
- Multi-AZ subnets
- Least-privilege security groups
- EC2 and RDS kept fully private
- Separate backend & environment code
- No circular dependencies
- Production-ready folder structure

 