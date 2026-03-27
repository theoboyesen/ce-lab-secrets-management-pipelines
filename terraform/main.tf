terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# =========================
# Database Secret
# =========================
resource "aws_secretsmanager_secret" "app_database" {
  name        = "${var.project_name}/${var.environment}/database-credentials"
  description = "Database credentials for ${var.project_name} (${var.environment})"

  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

resource "aws_secretsmanager_secret_version" "app_database" {
  secret_id = aws_secretsmanager_secret.app_database.id

  secret_string = jsonencode({
    username = "app_user"
    password = "pass"   
    host     = "db.example.internal"
    port     = 5432
    dbname   = "${var.project_name}-db"
  })
}

# =========================
# API Keys Secret
# =========================
resource "aws_secretsmanager_secret" "api_keys" {
  name        = "${var.project_name}/${var.environment}/api-keys"
  description = "Third-party API keys for ${var.project_name}"

  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

resource "aws_secretsmanager_secret_version" "api_keys" {
  secret_id = aws_secretsmanager_secret.api_keys.id

  secret_string = jsonencode({
    stripe_key   = "stripe_test_key"
    sendgrid_key = "sendgrid_test_key"
  })
}