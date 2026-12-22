output "karpenter_release_status" {
  value = helm_release.karpenter.status
}

output "eks_blueprints_addons_deployed" {
  value = {
    aws_load_balancer_controller = var.enable_aws_load_balancer_controller
    external_secrets             = var.enable_external_secrets
    metrics_server               = var.enable_metrics_server
    argocd                       = var.enable_argocd
  }
}
