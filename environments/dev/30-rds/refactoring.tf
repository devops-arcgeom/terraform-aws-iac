# Declarative state refactoring log — never run manual `terraform state mv/rm/import` in shared envs.
# Promote dev -> prod via PR, then clean up completed blocks in a follow-up PR.

# Example: move a resource into a module without recreating it
# moved {
#   from = aws_security_group.rds
#   to   = module.rds.aws_security_group.this
# }

# Example: adopt an existing AWS resource under Terraform management
# import {
#   to = module.rds.aws_security_group.this
#   id = "sg-0123456789abcdef0"
# }

# Example: stop managing a legacy resource without destroying it in AWS
# removed {
#   from = helm_release.legacy_addon
#   lifecycle {
#     destroy = false
#   }
# }
