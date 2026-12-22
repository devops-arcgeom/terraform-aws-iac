provider "aws" {
  region = "eu-central-1"

  default_tags {
    tags = {
      Project     = "acme-platform"
      Environment = "prod"
      ManagedBy   = "terraform"
      Layer       = "20-eks"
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

module "eks" {
  source = "../../../modules/eks"

  cluster_name                   = "acme-platform-prod-eks"
  cluster_version                = "1.31"
  vpc_id                         = data.terraform_remote_state.network.outputs.vpc_id
  private_subnet_ids             = data.terraform_remote_state.network.outputs.private_subnet_ids
  cluster_endpoint_public_access = false
  system_node_instance_types     = ["m6i.xlarge"]
  system_node_min_size           = 2
  system_node_max_size           = 4
  system_node_desired_size       = 3

  access_entries = {
    platform_admin = {
      principal_arn = "arn:aws:iam::333333333333:role/platform-admin"
      policy_associations = {
        admin = {
          policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
          access_scope = {
            type = "cluster"
          }
        }
      }
    }
  }
}

output "cluster_name" {
  value = module.eks.cluster_name
}

output "cluster_version" {
  value = module.eks.cluster_version
}

output "cluster_endpoint" {
  value = module.eks.cluster_endpoint
}

output "cluster_certificate_authority_data" {
  value     = module.eks.cluster_certificate_authority_data
  sensitive = true
}

output "oidc_provider_arn" {
  value = module.eks.oidc_provider_arn
}

output "node_security_group_id" {
  value = module.eks.node_security_group_id
}

output "karpenter_queue_name" {
  value = module.eks.karpenter_queue_name
}
