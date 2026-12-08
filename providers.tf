terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# AWS Provider Configuration for Orange App
provider "aws" {
  region = "eu-west-2"

  default_tags {
    tags = {
      Project     = "Orange App"
      Environment = "My Terraform Lab"
    }
  }
  # access_key = "my-access-key"
  # secret_key = "my-secret-key"
}