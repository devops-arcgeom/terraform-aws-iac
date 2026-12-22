terraform {
  required_version = ">= 1.10"

  backend "s3" {
    bucket       = "acme-platform-dev-tfstate-111111111111"
    key          = "dev/40-k8s-addons/terraform.tfstate"
    region       = "eu-central-1"
    encrypt      = true
    use_lockfile = true
  }
}
