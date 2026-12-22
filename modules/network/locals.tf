locals {
  name    = "${var.project}-${var.environment}-vpc"
  is_prod = var.environment == "prod"
}
