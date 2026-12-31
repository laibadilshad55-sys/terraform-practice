
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.0"
    }
  }
}
provider "aws" {
  region = "ap-southeast-2"
}
# Automatically fetches the latest Amazon Linux 2023 AMI (no SSM needed)
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}
# 1. EC2 Instance (Free Tier eligible)
resource "aws_instance" "my_ec2" {
  ami           = data.aws_ami.amazon_linux.id
  instance_type = "t3.micro"
  tags = {
    Name = "Assignment3-EC2-Instance"
  }
}
# Random suffix so the S3 bucket name is globally unique
resource "random_id" "bucket_suffix" {
  byte_length = 4
}
# 2. S3 Bucket
resource "aws_s3_bucket" "my_s3_bucket" {
  bucket        = "devops-assignment3-bucket-${random_id.bucket_suffix.hex}"
  force_destroy = true
  tags = {
    Name = "Assignment3-S3-Bucket"
  }
}
# 3. MySQL RDS Instance (Free Tier eligible)
resource "aws_db_instance" "my_mysql_rds" {
  identifier          = "assignment3-mysql-db"
  allocated_storage   = 20
  storage_type        = "gp2"
  engine              = "mysql"
  engine_version      = "8.4"
  instance_class      = "db.t3.micro"
  db_name             = "assignment3db"
  username            = "admin"
  password            = "DevOpsPass123!"
  skip_final_snapshot = true
  publicly_accessible = false
  tags = {
    Name = "Assignment3-MySQL-RDS"
  }
}
# Outputs shown after terraform apply
output "ec2_instance_id" {
  value = aws_instance.my_ec2.id
}
output "s3_bucket_name" {
  value = aws_s3_bucket.my_s3_bucket.bucket
}
output "rds_endpoint" {
  value = aws_db_instance.my_mysql_rds.endpoint
}
