data "aws_subnets" "subnets" {
  filter {
    name   = "vpc-id"
    values = ["${var.vpcid}"]
  }
  filter {
    name   = "tag:Name"
    values = ["dac-uag2-prod-PROD-Private-*"]
  }
}

# Stable random suffix (persists in state)
# resource "random_id" "replica_snap" {
#   byte_length = 4
# }
# locals {
#   # must start with a letter; only letters/numbers/hyphens
#   replica_identifier = "dac-${var.rds_instance_name}-${var.env_name}-ro"
#   snap_suffix        = random_id.replica_snap.hex
# }

resource "aws_db_subnet_group" "rds_subnet_group" {
  name        = "hawkeye-rds-subnet-group"
  subnet_ids  = ["subnet-09a0a3324a65aa1c3","subnet-09d515274f0da4d32"]
  description = "Subnet group for Prod RDS instance"
}

# Generate a random password
resource "random_password" "rds_password" {
  length           = 24
  special          = true
  # Exclude / @ " and space (and avoid backticks just to be safe)
  override_special = "!#$%^&*()_+-=[]{}|:,.?~^" 
  min_upper        = 1
  min_lower        = 1
  min_numeric      = 1
  min_special      = 1
}

# Create the Secrets in AWS Secrets Manager
resource "aws_secretsmanager_secret" "rds_secret" {
  name_prefix         = "hawkeye-db-${var.env_name}-credentials"
  description         = "Credentials for RDS PostgreSQL instance"
}

# Store the generated random password in AWS Secrets Manager
resource "aws_secretsmanager_secret_version" "rds_secret_version" {
  secret_id     = aws_secretsmanager_secret.rds_secret.id
  secret_string = jsonencode({
    username = "master_user" # Master username for the RDS instance
    password = random_password.rds_password.result # Use the randomly generated password
  })
}

# Define the RDS module source and specific version
module "rds" {
  source  = "terraform-aws-modules/rds/aws"
  version = "6.12.0" # Specify the exact version you want to use
  
  identifier     = "dac-${var.rds_instance_name}-${var.env_name}"
  engine         = "postgres" # Set to PostgreSQL engine
  engine_version = "17.5"   # Specify the version for PostgreSQL
  major_engine_version = "17"
  instance_class      = var.rds_instance_class
  allocated_storage   = var.rds_allocated_storage
  manage_master_user_password = false
  username         = "master_user" # Master username for the RDS instance
  password         = random_password.rds_password.result # Use the randomly generated password
  db_name             = "hawkeye_db" # Name of the database to create
  family = "postgres17"  # Required to specify the DB engine family

  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  subnet_ids             = data.aws_subnets.subnets.ids  # Use the subnets from the data source

  publicly_accessible = false # Set to true if you need the instance to be publicly accessible
  multi_az            = false # Set to true if you need Multi-AZ deployment for high availability

  storage_encrypted = true
  iam_database_authentication_enabled = true
  db_subnet_group_name = aws_db_subnet_group.rds_subnet_group.name  # Referencing the DB Subnet Group

  # Disable the DB Option Group creation
  create_db_option_group = false  # Set this to false to disable DB Option Group creation

  # Backup and Maintenance Window Configuration
  backup_retention_period = 7   # Days to retain backups (automated backups enabled if greater than 0)
  maintenance_window = "Sun:03:00-Sun:05:00" # Modify as needed
  # Ensure a final snapshot is taken on destroy
  skip_final_snapshot       = true
  #final_snapshot_identifier_prefix = "final-${var.rds_instance_name}-${var.env_name}-${local.snapshot_suffix}"
  depends_on = [ aws_db_subnet_group.rds_subnet_group ]
}

# Security Group for RDS instance (Only Lambda access)
resource "aws_security_group" "rds_sg" {
  name        = "hawkeye-db-sg"
  description = "Security group for RDS PostgreSQL instance"
  vpc_id      = var.vpcid  # Use the VPC ID from your variables

  # Allow access only from Lambda Security Group
  ingress {
    description = "SM Onprem Network"
    from_port   = 5432  # PostgreSQL default port
    to_port     = 5432
    protocol    = "tcp"
    security_groups = [aws_security_group.lambda_sg.id]  # Only Lambda's SG can access the RDS
    cidr_blocks     = ["10.110.0.0/16", "10.56.0.0/16", "10.143.183.160/27", "10.143.184.128/27"] # Allow access from specific IP ranges
  }

  egress {
    description = "VPC Subnet Traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["10.182.201.0/24"]
  }
}

# Security Group for Lambda function
resource "aws_security_group" "lambda_sg" {
  name        = "dac-hawkeye-lambda-sg"
  description = "Security group for Hawkeye Lambda function"
  vpc_id      = var.vpcid

  egress {
    description = "VPC Subnet Traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["10.182.201.0/24"]
  }
}

#Data source to get the primary RDS instance ARN
data "aws_db_instance" "primary_db" {
  db_instance_identifier = module.rds.db_instance_identifier  # Referencing the primary DB instance's identifier
  depends_on = [ module.rds ]
}

# data "aws_db_subnet_group" "rds_subnet_group" {
#   name = aws_db_subnet_group.rds_subnet_group.name
# }
# Create Read Replica for the RDS instance
resource "aws_db_instance" "read_replica" {
  # Specify that this is a read replica
  replicate_source_db = data.aws_db_instance.primary_db.db_instance_arn  # Use the identifier of the primary DB instance

  instance_class      = var.rds_instance_class
  #allocated_storage   = var.rds_replica_allocated_storage
  engine              = "postgres"  # Same engine as the primary instance
  engine_version      = "17.5"     # Same version as the primary instance
  db_subnet_group_name = aws_db_subnet_group.rds_subnet_group.id
  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  publicly_accessible = false
  multi_az            = false
  storage_encrypted   = true
  manage_master_user_password = false
  skip_final_snapshot       = true
  #final_snapshot_identifier = "final-${local.replica_identifier}-${local.snap_suffix}"
  depends_on = [ module.rds, aws_db_subnet_group.rds_subnet_group, aws_security_group.rds_sg ]
}


# Output the RDS endpoint for the read replica
output "read_replica_endpoint" {
  value = aws_db_instance.read_replica.endpoint
}

output "rds_endpoint" {
  value = module.rds.db_instance_endpoint
}

output "subnet_ids" {
  value = data.aws_subnets.subnets.ids
}