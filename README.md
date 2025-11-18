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
        

🏗️ Architecture Overview
✔ Tier 1 — VPC & Networking Module

VPC (10.0.0.0/16)

2 Public subnets (Multi-AZ)

2 Private subnets (Multi-AZ)

Internet Gateway

NAT Gateway

Route tables + associations

✔ Tier 2 — Application Layer

Application Load Balancer (ALB)

ALB Listener (port 80)

ALB Target Group

Security group for ALB (ingress 80)

Private EC2 instance running NGINX

EC2 SG allowing only ALB → EC2 traffic

✔ Tier 3 — Database Layer

RDS MySQL instance (db.t3.micro)

Multi-AZ subnet group from private subnets

Security group allowing only EC2 → RDS traffic

✔ Terraform Remote Backend

S3 bucket for storing remote Terraform state

DynamoDB table for state locking

🌐 High-Level Architecture Diagram
                    +-----------------------------+
                    |        Internet User        |
                    +--------------+--------------+
                                   |
                              HTTP :80
                                   |
                        +----------▼-----------+
                        |  Application LB      |
                        +----------+-----------+
                                   |
                           Forward to Target Group
                                   |
                    +--------------▼--------------+
                    |       EC2 (Private)         |
                    |    NGINX Web Server         |
                    +--------------+--------------+
                                   |
                             MySQL :3306
                                   |
                     +-------------▼--------------+
                     |          RDS MySQL         |
                     |       (Private Subnets)    |
                     +-----------------------------+

🧩 Remote Backend Setup

The backend terraform project (backend/) creates:

S3 Bucket → stores terraform state

DynamoDB Table → state locking

Example
resource "aws_s3_bucket" "terraform_state" {
  bucket = "terraform-project1-statefile"
}

resource "aws_dynamodb_table" "terraform_lock" {
  name         = "terraform-project1-lock"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }
}


Run backend setup first:

cd backend
terraform init
terraform apply

⚙️ Deploying the 3-Tier Infrastructure
1️⃣ Move to environment folder
cd envs/dev

2️⃣ Initialize Terraform (connects to S3 backend)
terraform init

3️⃣ Validate
terraform validate

4️⃣ Preview plan
terraform plan

5️⃣ Deploy infrastructure
terraform apply

6️⃣ Destroy infrastructure
terraform destroy

📤 Outputs (example)

Running:

terraform output


Returns values like:

alb_dns_name = "app-alb-xxxxx.us-east-1.elb.amazonaws.com"
aws_region   = "us-east-1"
instance_private_ip = "10.0.3.15"
rds_endpoint = "mydb.abcd1234.us-east-1.rds.amazonaws.com"

🔧 Modules Breakdown
🟩 VPC Module

Inputs:

vpc_cidr

public_subnets

private_subnets

azs

Outputs:

vpc_id

public_subnets

private_subnets

🟦 ALB Module

Inputs:

vpc_id

public_subnets

Outputs:

alb_sg

alb_dns

🟧 EC2 Module

Inputs:

vpc_id

private_subnet

alb_sg

ami

instance_type

key_name

Outputs:

ec2_sg

instance_id

private_ip

🟥 RDS Module

Inputs:

vpc_id

private_subnets

ec2_sg

db_user

db_pass

Outputs:

db_endpoint

db_sg

⭐ Features Demonstrated

✔ Fully modular Terraform design
✔ Production-grade remote backend
✔ High availability with multi-AZ subnets
✔ Private compute + private database
✔ Secure traffic flow (ALB → EC2 → RDS)
✔ Infrastructure separation (backend, modules, envs)
✔ Reusable modules across environments
✔ Clean and scalable folder structure

📌 Best Practices Followed

Remote state + locking

Module-based architecture

AZ-aware subnet design

Security-first networking (least privilege)

Environment separation (dev, staging, prod possible)

Outputs correctly exported

No circular dependencies

Resource naming conventions