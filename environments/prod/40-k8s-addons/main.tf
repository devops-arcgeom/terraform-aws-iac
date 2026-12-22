provider "aws" {
  region = "eu-central-1"
}

data "terraform_remote_state" "eks" {
  backend = "s3"
  config = {
    bucket = "acme-platform-prod-tfstate-333333333333"
    key    = "prod/20-eks/terraform.tfstate"
    region = "eu-central-1"
  }
}

provider "helm" {
  kubernetes {
    host                   = data.terraform_remote_state.eks.outputs.cluster_endpoint
    cluster_ca_certificate = base64decode(data.terraform_remote_state.eks.outputs.cluster_certificate_authority_data)

    exec {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "aws"
      args        = ["eks", "get-token", "--cluster-name", data.terraform_remote_state.eks.outputs.cluster_name]
    }
  }
}

provider "kubernetes" {
  host                   = data.terraform_remote_state.eks.outputs.cluster_endpoint
  cluster_ca_certificate = base64decode(data.terraform_remote_state.eks.outputs.cluster_certificate_authority_data)

  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args        = ["eks", "get-token", "--cluster-name", data.terraform_remote_state.eks.outputs.cluster_name]
  }
}

module "k8s_addons" {
  source = "../../../modules/k8s-addons"

  cluster_name         = data.terraform_remote_state.eks.outputs.cluster_name
  cluster_endpoint     = data.terraform_remote_state.eks.outputs.cluster_endpoint
  cluster_version      = data.terraform_remote_state.eks.outputs.cluster_version
  oidc_provider_arn    = data.terraform_remote_state.eks.outputs.oidc_provider_arn
  karpenter_queue_name = data.terraform_remote_state.eks.outputs.karpenter_queue_name
}
