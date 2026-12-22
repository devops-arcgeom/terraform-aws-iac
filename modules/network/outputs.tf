output "vpc_id" {
  description = "ID of the VPC."
  value       = module.vpc.vpc_id
}

output "private_subnet_ids" {
  description = "IDs of private subnets for EKS workloads."
  value       = module.vpc.private_subnets
}

output "public_subnet_ids" {
  description = "IDs of public subnets for ingress and NAT gateways."
  value       = module.vpc.public_subnets
}

output "database_subnet_group_name" {
  description = "Name of the isolated RDS database subnet group."
  value       = module.vpc.database_subnet_group_name
}
