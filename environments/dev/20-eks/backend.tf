terraform {
  required_version = ">= 1.10"

  backend "s3" {
    bucket       = "acme-platform-dev-tfstate-111111111111"
    key          = "dev/20-eks/terraform.tfstate"
    region       = "eu-central-1"
    encrypt      = true
    use_lockfile = true
  }
}
