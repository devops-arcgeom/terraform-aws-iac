provider "aws" {
  region = "eu-central-1"

  default_tags {
    tags = {
      Project     = "acme-platform"
      Environment = "dev"
      ManagedBy   = "terraform"
      Layer       = "10-network"
    }
  }
}

module "network" {
  source = "../../../modules/network"

  project          = "acme-platform"
  environment      = "dev"
  vpc_cidr         = "10.10.0.0/16"
  azs              = ["eu-central-1a", "eu-central-1b"]
  public_subnets   = ["10.10.1.0/24", "10.10.2.0/24"]
  private_subnets  = ["10.10.11.0/24", "10.10.12.0/24"]
  database_subnets = ["10.10.21.0/24", "10.10.22.0/24"]
  eks_cluster_name = "acme-platform-dev-eks"
  enable_flow_log  = false
}

output "vpc_id" {
  value = module.network.vpc_id
}

output "private_subnet_ids" {
  value = module.network.private_subnet_ids
}

output "database_subnet_group_name" {
  value = module.network.database_subnet_group_name
}
