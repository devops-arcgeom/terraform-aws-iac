locals {
  final_snapshot_identifier = var.skip_final_snapshot ? null : "${var.identifier}-final"
}
