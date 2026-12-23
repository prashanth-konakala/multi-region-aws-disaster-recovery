terraform {
  required_version = ">= 1.6"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
  # Configure a remote backend (S3 + DynamoDB lock) for real use.
  # backend "s3" {}
}

provider "aws" {
  alias  = "primary"
  region = var.primary_region

  default_tags {
    tags = merge(var.tags, {
      Project     = "multi-region-aws-disaster-recovery"
      Environment = var.environment
      ManagedBy   = "terraform"
    })
  }
}

provider "aws" {
  alias  = "secondary"
  region = var.secondary_region

  default_tags {
    tags = merge(var.tags, {
      Project     = "multi-region-aws-disaster-recovery"
      Environment = var.environment
      ManagedBy   = "terraform"
    })
  }
}

module "primary" {
  source = "./modules/regional-stack"
  providers = {
    aws = aws.primary
  }

  name              = "${var.name}-${var.environment}-primary"
  image             = var.image
  container_port    = var.container_port
  health_check_path = var.health_check_path
  desired_count     = var.primary_desired_count
  tags              = var.tags
}

module "secondary" {
  source = "./modules/regional-stack"
  providers = {
    aws = aws.secondary
  }

  name              = "${var.name}-${var.environment}-secondary"
  image             = var.image
  container_port    = var.container_port
  health_check_path = var.health_check_path
  desired_count     = var.secondary_desired_count
  tags              = var.tags
}
