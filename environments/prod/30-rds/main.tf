provider "aws" {
  region = "eu-central-1"

  default_tags {
    tags = {
      Project     = "acme-platform"
      Environment = "prod"
      ManagedBy   = "terraform"
      Layer       = "30-rds"
    }
  }
}

data "terraform_remote_state" "network" {
  backend = "s3"
  config = {
    bucket = "acme-platform-prod-tfstate-333333333333"
    key    = "prod/10-network/terraform.tfstate"
    region = "eu-central-1"
  }
}

data "terraform_remote_state" "eks" {
  backend = "s3"
  config = {
    bucket = "acme-platform-prod-tfstate-333333333333"
    key    = "prod/20-eks/terraform.tfstate"
    region = "eu-central-1"
  }
}

module "rds" {
  source = "../../../modules/rds"

  identifier                 = "acme-platform-prod-pg"
  vpc_id                     = data.terraform_remote_state.network.outputs.vpc_id
  database_subnet_group_name = data.terraform_remote_state.network.outputs.database_subnet_group_name
  eks_node_security_group_id = data.terraform_remote_state.eks.outputs.node_security_group_id
  instance_class             = "db.r6g.large"
  allocated_storage          = 100
  max_allocated_storage      = 500
  multi_az                   = true
  deletion_protection        = true
  skip_final_snapshot        = false
  backup_retention_period    = 14
}
