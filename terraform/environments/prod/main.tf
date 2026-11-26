terraform {
  required_version = ">= 1.8.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

module "audit_bucket" {
  source      = "../../modules/audit-bucket"
  bucket_name = var.audit_bucket_name

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
    PartOf      = "gitops-starter"
  }
}
