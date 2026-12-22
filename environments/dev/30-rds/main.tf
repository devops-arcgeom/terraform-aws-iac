provider "aws" {
  region = "eu-central-1"

  default_tags {
    tags = {
      Project     = "acme-platform"
      Environment = "dev"
      ManagedBy   = "terraform"
      Layer       = "30-rds"
    }
  }
}

data "terraform_remote_state" "network" {
  backend = "s3"
  config = {
    bucket = "acme-platform-dev-tfstate-111111111111"
    key    = "dev/10-network/terraform.tfstate"
    region = "eu-central-1"
  }
}

data "terraform_remote_state" "eks" {
  backend = "s3"
  config = {
    bucket = "acme-platform-dev-tfstate-111111111111"
    key    = "dev/20-eks/terraform.tfstate"
    region = "eu-central-1"
  }
}

module "rds" {
  source = "../../../modules/rds"

  identifier                 = "acme-platform-dev-pg"
  vpc_id                     = data.terraform_remote_state.network.outputs.vpc_id
  database_subnet_group_name = data.terraform_remote_state.network.outputs.database_subnet_group_name
  eks_node_security_group_id = data.terraform_remote_state.eks.outputs.node_security_group_id
  instance_class             = "db.t4g.medium"
  multi_az                   = false
  deletion_protection        = false
  skip_final_snapshot        = true
  backup_retention_period    = 3
}
