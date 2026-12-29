terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

variable "db_password" {
  description = "MySQL admin password (minimum 8 characters)"
  type        = string
  sensitive   = true
}

# Latest Ubuntu 24.04 image
data "aws_ssm_parameter" "ubuntu" {
  name = "/aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id"
}

resource "aws_instance" "web" {
  ami           = data.aws_ssm_parameter.ubuntu.value
  instance_type = "t3.micro"

  tags = {
    Name = "terraform-practice-ec2"
  }
}

resource "aws_db_instance" "mysql" {
  identifier          = "terraform-practice-db"
  engine              = "mysql"
  engine_version      = "8.4"
  instance_class      = "db.t3.micro"
  allocated_storage   = 20
  db_name             = "practicedb"
  username            = "admin"
  password            = var.db_password
  publicly_accessible = false
  skip_final_snapshot = true
}

resource "random_id" "suffix" {
  byte_length = 4
}

resource "aws_s3_bucket" "bucket" {
  bucket = "terraform-practice-${random_id.suffix.hex}"
}

output "ec2_public_ip" {
  value = aws_instance.web.public_ip
}

output "rds_endpoint" {
  value = aws_db_instance.mysql.endpoint
}

output "s3_bucket_name" {
  value = aws_s3_bucket.bucket.bucket
}
