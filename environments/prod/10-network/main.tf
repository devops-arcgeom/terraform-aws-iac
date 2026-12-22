provider "aws" {
  region = "eu-central-1"

  default_tags {
    tags = {
      Project     = "acme-platform"
      Environment = "prod"
      ManagedBy   = "terraform"
      Layer       = "10-network"
    }
  }
}

module "network" {
  source = "../../../modules/network"

  project          = "acme-platform"
  environment      = "prod"
  vpc_cidr         = "10.30.0.0/16"
  azs              = ["eu-central-1a", "eu-central-1b", "eu-central-1c"]
  public_subnets   = ["10.30.1.0/24", "10.30.2.0/24", "10.30.3.0/24"]
  private_subnets  = ["10.30.11.0/24", "10.30.12.0/24", "10.30.13.0/24"]
  database_subnets = ["10.30.21.0/24", "10.30.22.0/24", "10.30.23.0/24"]
  eks_cluster_name = "acme-platform-prod-eks"
  enable_flow_log  = true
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
