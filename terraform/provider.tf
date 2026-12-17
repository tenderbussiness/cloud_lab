terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws" #
      version = "~> 6.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}


provider "aws" {
  region = "eu-north-1"

  default_tags {
    tags = {
      Project   = "cloud-lab"
      ManagedBy = "terraform"
    }
  }
}
