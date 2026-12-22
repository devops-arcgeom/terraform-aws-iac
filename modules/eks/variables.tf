variable "cluster_name" {
  description = "EKS cluster name."
  type        = string
}

variable "cluster_version" {
  description = "Kubernetes minor version for EKS."
  type        = string
  default     = "1.31"
}

variable "vpc_id" {
  description = "VPC ID hosting the EKS cluster."
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for control plane ENIs and worker nodes."
  type        = list(string)
}

variable "cluster_endpoint_public_access" {
  description = "Expose EKS API endpoint publicly (set false on prod)."
  type        = bool
  default     = false
}

variable "cluster_endpoint_public_access_cidrs" {
  description = "Allowed CIDR blocks when public API access is enabled."
  type        = list(string)
  default     = []
}

variable "system_node_instance_types" {
  description = "EC2 instance types for the dedicated On-Demand system node group."
  type        = list(string)
  default     = ["m6i.large"]
}

variable "system_node_min_size" {
  type    = number
  default = 2
}

variable "system_node_max_size" {
  type    = number
  default = 4
}

variable "system_node_desired_size" {
  type    = number
  default = 2
}

variable "access_entries" {
  description = "EKS API Access Entries mapping IAM principals to cluster permissions."
  type        = any
  default     = {}
}
