variable "project" {
  description = "Short project identifier used in resource naming."
  type        = string
}

variable "environment" {
  description = "Deployment environment (dev or prod)."
  type        = string

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "environment must be either 'dev' or 'prod'."
  }
}

variable "vpc_cidr" {
  description = "CIDR block allocated to the VPC."
  type        = string
}

variable "azs" {
  description = "Availability zones to span subnets across."
  type        = list(string)
}

variable "public_subnets" {
  description = "CIDR blocks for public subnets (NAT gateways and public ALBs)."
  type        = list(string)
}

variable "private_subnets" {
  description = "CIDR blocks for private subnets (EKS nodes and internal ALBs)."
  type        = list(string)
}

variable "database_subnets" {
  description = "CIDR blocks for isolated database subnets (no internet route)."
  type        = list(string)
}

variable "eks_cluster_name" {
  description = "Target EKS cluster name used for Karpenter subnet discovery tags."
  type        = string
}

variable "enable_flow_log" {
  description = "Enable VPC Flow Logs to CloudWatch."
  type        = bool
  default     = true
}
