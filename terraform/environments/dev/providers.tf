provider "aws" {
  region  = var.aws_region
  profile = "inventario-dev"

  default_tags {
    tags = {
      Project     = "inventario-aws-icc"
      Environment = "dev"
      ManagedBy   = "Terraform"
      Group       = "Grupo-05"
    }
  }
}