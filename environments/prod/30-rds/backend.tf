terraform {
  required_version = ">= 1.10"

  backend "s3" {
    bucket       = "acme-platform-prod-tfstate-333333333333"
    key          = "prod/30-rds/terraform.tfstate"
    region       = "eu-central-1"
    encrypt      = true
    use_lockfile = true
  }
}
