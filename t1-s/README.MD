# Terraform RDS PostgreSQL Setup with Lambda Access and AWS Secrets Manager

## Overview

This Terraform script provisions an Amazon RDS PostgreSQL instance with the following features:

- **AWS Secrets Manager**: Securely stores and retrieves the RDS credentials (username and password).
- **Lambda Access**: Configures the security group to allow access only from a specific Lambda function.
- **Backup and Maintenance Windows**: Configures automated backups and defines the maintenance window for RDS operations.
- **VPC and Subnet**: Assumes an existing VPC and subnet configuration.
- **Security Group**: Ensures that only the Lambda function has access to the RDS instance.

## Prerequisites

Before you begin, ensure that you have:

- An **AWS account** with appropriate permissions to create and manage RDS, VPC, Lambda, and Secrets Manager resources.
- **Terraform** installed on your local machine.
- Existing **VPC** and **subnet** in your AWS account.
- A **Lambda function** created in the same VPC as the RDS instance (if you want Lambda to access the RDS instance).

## Directory Structure
``` bash
.
├── main.tf # Main Terraform configuration
├── variables.tf # Variables to define VPC and subnet
├── terraform.tfvars # Values for variables
└── README.md # Documentation

```


## Variables

### `variables.tf`

Define the following variables:

```hcl
variable "vpcid" {
  description = "The ID of the existing VPC"
  type        = string
}

variable "subnet_ids" {
  description = "The subnet IDs where RDS will be deployed"
  type        = list(string)
}
terraform.tfvars
Create a terraform.tfvars file to provide values for the variables:

vpcid      = "vpc-12345678"  # Replace with your VPC ID
subnet_ids = ["subnet-abcde123", "subnet-xyz12345"]  # Replace with your subnet IDs
Resources Managed by Terraform
RDS PostgreSQL Instance: A PostgreSQL database instance configured with the specified parameters, including backup retention and maintenance window.

AWS Secrets Manager: Stores the database credentials (username and password) for RDS access.

Security Groups: Configures security groups to allow communication between the RDS instance and Lambda function only.

Random Password: Generates a random password for the RDS instance and stores it securely in AWS Secrets Manager.

Example Configuration
main.tf
hcl

# Generate a random password
resource "random_password" "rds_password" {
  length  = 16
  special = true
  upper   = true
  lower   = true
  numeric = true
}

# Create the Secrets in AWS Secrets Manager
resource "aws_secretsmanager_secret" "rds_secret" {
  name        = "hawkeye-db-credentials"
  description = "Credentials for RDS PostgreSQL instance"
}

# Store the generated random password in AWS Secrets Manager
resource "aws_secretsmanager_secret_version" "rds_secret_version" {
  secret_id     = aws_secretsmanager_secret.rds_secret.id
  secret_string = jsonencode({
    username = "admin"
    password = random_password.rds_password.result # Use the randomly generated password
  })
}

# Define the RDS module source and specific version
module "rds" {
  source  = "terraform-aws-modules/rds/aws"
  version = "6.12.0"
  
  # Configuration for the RDS instance
  identifier     = "scmc-hawkeye-db-instance"
  engine         = "postgresql"
  engine_version = "13.4"
  instance_class = "db.t3.large"
  allocated_storage = 100
  db_name = "hawkeye_database"
  username = jsondecode(aws_secretsmanager_secret_version.rds_secret_version.secret_string)["username"]
  password = jsondecode(aws_secretsmanager_secret_version.rds_secret_version.secret_string)["password"]
  parameter_group_name = "default.postgres13"

  # VPC and Security group configuration
  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  subnet_ids = [var.subnet_ids]

  publicly_accessible = false
  multi_az = false
  storage_encrypted = true
  iam_database_authentication_enabled = false

  # Backup and Maintenance Window Configuration
  backup_retention_period = 7
  preferred_backup_window = "07:00-09:00"
  preferred_maintenance_window = "Sun:03:00-Sun:05:00"
}

# Security Group for RDS instance (Only Lambda access)
resource "aws_security_group" "rds_sg" {
  name        = "hawkeye-db-sg"
  description = "Security group for RDS PostgreSQL instance"
  vpc_id      = var.vpcid  # Use the VPC ID from your variables

  # Allow access only from Lambda Security Group
  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    security_groups = [aws_security_group.lambda_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["10.52.240.0/22"]
  }
}

# Security Group for Lambda function
resource "aws_security_group" "lambda_sg" {
  name        = "scmc-hawkeye-lambda-sg"
  description = "Security group for Hawkeye Lambda function"
  vpc_id      = var.vpcid

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["10.52.240.0/22"]
  }
}

# Output the RDS endpoint
output "rds_endpoint" {
  value = module.rds.endpoint
}

# Output the secret ARN for reference
output "rds_secret_arn" {
  value = aws_secretsmanager_secret.rds_secret.arn
}

# Output the generated random password for reference (optional)
output "generated_rds_password" {
  value = random_password.rds_password.result
}
## How to Use the Script
Initialize Terraform: Run the following command to initialize the working directory containing the Terraform configuration files:

```bash
    terraform init
```
Review the Plan: This command creates an execution plan, which shows the actions Terraform will take to create or modify the resources:

```bash

    terraform plan
```
Apply the Configuration: Run the following command to apply the configuration and create the RDS instance, Secrets Manager secret, security groups, and any other resources defined in the Terraform script:

```bash

    terraform apply
```
Confirm the action when prompted.

Verify Outputs: After successful application, you can check the outputs defined in the script, such as the RDS endpoint and Secret ARN.

Resources Created
RDS PostgreSQL Instance: A PostgreSQL database instance.

Secrets Manager Secret: Stores database credentials securely.

Security Groups: Controls access between the Lambda function and the RDS instance.

Random Password: A randomly generated password stored securely in AWS Secrets Manager.

## Cleanup
To destroy the resources created by this script, use the following Terraform command:

```bash

    terraform destroy
```
Confirm the action when prompted.

CREATE USER dac_prod_admin WITH PASSWORD 'Qy2w6jmdwLeD)XaYpzv3E';

GRANT ALL PRIVILEGES ON DATABASE hawkeye_db TO dac_prod_admin;
