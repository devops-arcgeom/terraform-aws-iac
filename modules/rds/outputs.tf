output "db_instance_endpoint" {
  value = module.db.db_instance_endpoint
}

output "db_instance_address" {
  value = module.db.db_instance_address
}

output "db_master_user_secret_arn" {
  value = module.db.db_instance_master_user_secret_arn
}

output "security_group_id" {
  value = aws_security_group.this.id
}
