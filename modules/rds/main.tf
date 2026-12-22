resource "aws_security_group" "this" {
  name_prefix = "${var.identifier}-rds-"
  description = "Security group for ${var.identifier} RDS instance"
  vpc_id      = var.vpc_id

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_ingress_rule" "from_eks" {
  security_group_id            = aws_security_group.this.id
  description                  = "Allow PostgreSQL strictly from EKS worker nodes"
  referenced_security_group_id = var.eks_node_security_group_id
  from_port                    = var.port
  to_port                      = var.port
  ip_protocol                  = "tcp"
}

module "db" {
  source  = "terraform-aws-modules/rds/aws"
  version = "~> 6.10"

  identifier     = var.identifier
  engine         = var.engine
  engine_version = var.engine_version
  family         = var.family
  instance_class = var.instance_class

  allocated_storage     = var.allocated_storage
  max_allocated_storage = var.max_allocated_storage
  storage_encrypted     = true
  kms_key_id            = var.kms_key_arn

  db_name  = var.db_name
  username = var.master_username
  port     = var.port

  # Master password is generated and rotated in AWS Secrets Manager (never stored in tfvars)
  manage_master_user_password = true

  db_subnet_group_name   = var.database_subnet_group_name
  vpc_security_group_ids = [aws_security_group.this.id]
  publicly_accessible    = false

  multi_az                  = var.multi_az
  deletion_protection       = var.deletion_protection
  skip_final_snapshot       = var.skip_final_snapshot
  final_snapshot_identifier = local.final_snapshot_identifier
  backup_retention_period   = var.backup_retention_period

  performance_insights_enabled = true
  monitoring_interval          = 60
  create_monitoring_role       = true
}
