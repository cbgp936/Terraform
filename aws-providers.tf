#Terraform Version details
terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "6.13.0"
    }
  }
}


# Terraform requires to pass the AWS providers
provider "aws" {
  region =  "ap-south-1"
}
