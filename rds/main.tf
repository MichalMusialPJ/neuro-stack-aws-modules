locals {
  name = format("%s-rds-%s", var.name_prefix, var.db_name)
  tags = merge(var.tags, { ManagedBy = "terraform" })

  create_parameter_group = var.parameter_group_family != null
}

resource "aws_db_subnet_group" "this" {
  name        = local.name
  description = format("Subnet group for %s", local.name)
  subnet_ids  = var.subnet_ids

  tags = merge({ Name = local.name }, local.tags)
}

resource "aws_security_group" "this" {
  name        = format("%s-sg", local.name)
  description = format("Security group for %s", local.name)
  vpc_id      = var.vpc_id

  tags = merge({ Name = format("%s-sg", local.name) }, local.tags)

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_ingress_rule" "from_security_group" {
  # count, not for_each: the IDs are often unknown until apply
  count = length(var.allowed_security_group_ids)

  security_group_id            = aws_security_group.this.id
  description                  = "Database access from security group"
  from_port                    = var.port
  to_port                      = var.port
  ip_protocol                  = "tcp"
  referenced_security_group_id = var.allowed_security_group_ids[count.index]

  tags = local.tags
}

resource "aws_vpc_security_group_ingress_rule" "from_cidr" {
  count = length(var.allowed_cidr_blocks)

  security_group_id = aws_security_group.this.id
  description       = "Database access from CIDR"
  from_port         = var.port
  to_port           = var.port
  ip_protocol       = "tcp"
  cidr_ipv4         = var.allowed_cidr_blocks[count.index]

  tags = local.tags
}

resource "aws_db_parameter_group" "this" {
  count = local.create_parameter_group ? 1 : 0

  name        = local.name
  description = format("Parameter group for %s", local.name)
  family      = var.parameter_group_family

  dynamic "parameter" {
    for_each = var.parameters

    content {
      name         = parameter.value.name
      value        = parameter.value.value
      apply_method = parameter.value.apply_method
    }
  }

  tags = merge({ Name = local.name }, local.tags)

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_db_instance" "this" {
  identifier = local.name

  engine         = var.engine
  engine_version = var.engine_version
  instance_class = var.instance_class

  allocated_storage     = var.allocated_storage
  max_allocated_storage = var.max_allocated_storage > 0 ? var.max_allocated_storage : null
  storage_type          = var.storage_type
  storage_encrypted     = true
  kms_key_id            = var.storage_kms_key_id

  db_name                     = var.database_name
  username                    = var.username
  password                    = var.manage_master_user_password ? null : var.password
  manage_master_user_password = var.manage_master_user_password ? true : null
  port                        = var.port

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.this.id]
  parameter_group_name   = try(aws_db_parameter_group.this[0].name, null)
  publicly_accessible    = var.publicly_accessible
  multi_az               = var.multi_az

  backup_retention_period    = var.backup_retention_period
  backup_window              = var.backup_window
  maintenance_window         = var.maintenance_window
  auto_minor_version_upgrade = var.auto_minor_version_upgrade
  copy_tags_to_snapshot      = true

  deletion_protection       = var.deletion_protection
  skip_final_snapshot       = var.skip_final_snapshot
  final_snapshot_identifier = var.skip_final_snapshot ? null : format("%s-final", local.name)
  apply_immediately         = var.apply_immediately

  tags = merge({ Name = local.name }, local.tags)

  lifecycle {
    precondition {
      condition     = var.manage_master_user_password || var.password != null
      error_message = "Set password, or enable manage_master_user_password."
    }
  }
}
