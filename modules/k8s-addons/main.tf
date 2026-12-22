# 1. Karpenter controller pinned to the dedicated On-Demand system node group
resource "helm_release" "karpenter" {
  name             = "karpenter"
  namespace        = local.karpenter_namespace
  create_namespace = false
  repository       = "oci://public.ecr.aws/karpenter"
  chart            = "karpenter"
  version          = var.karpenter_version
  wait             = true

  values = [
    yamlencode({
      replicas = 2

      serviceAccount = {
        name = local.karpenter_service_account
      }

      settings = {
        clusterName       = var.cluster_name
        interruptionQueue = var.karpenter_queue_name
      }

      nodeSelector = {
        "karpenter.sh/controller" = "true"
      }

      tolerations = [
        {
          key      = "CriticalAddonsOnly"
          operator = "Exists"
        }
      ]
    })
  ]
}

# 2. Core cluster bootstrap addons (workload charts and NodePools live in GitOps)
module "eks_blueprints_addons" {
  source  = "aws-ia/eks-blueprints-addons/aws"
  version = "~> 1.19"

  cluster_name      = var.cluster_name
  cluster_endpoint  = var.cluster_endpoint
  cluster_version   = var.cluster_version
  oidc_provider_arn = var.oidc_provider_arn

  enable_aws_load_balancer_controller = var.enable_aws_load_balancer_controller
  enable_external_secrets             = var.enable_external_secrets
  enable_metrics_server               = var.enable_metrics_server
  enable_external_dns                 = var.enable_external_dns
  enable_cert_manager                 = var.enable_cert_manager
  enable_argocd                       = var.enable_argocd

  depends_on = [helm_release.karpenter]
}
