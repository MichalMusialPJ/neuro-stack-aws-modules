locals {
  name = format("%s-ec2-%s", var.name_prefix, var.instance_name)
  tags = merge(var.tags, { ManagedBy = "terraform" })
}

data "aws_ssm_parameter" "al2023" {
  count = var.ami_id == null ? 1 : 0

  name = format("/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-%s", var.architecture)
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

resource "aws_vpc_security_group_ingress_rule" "this" {
  for_each = var.ingress_rules

  security_group_id            = aws_security_group.this.id
  description                  = each.value.description
  from_port                    = each.value.from_port
  to_port                      = each.value.to_port
  ip_protocol                  = each.value.protocol
  cidr_ipv4                    = each.value.cidr_ipv4
  cidr_ipv6                    = each.value.cidr_ipv6
  referenced_security_group_id = each.value.referenced_security_group_id

  tags = local.tags
}

resource "aws_vpc_security_group_egress_rule" "all" {
  security_group_id = aws_security_group.this.id
  description       = "Allow all outbound traffic"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"

  tags = local.tags
}

resource "aws_instance" "this" {
  ami                         = var.ami_id != null ? var.ami_id : nonsensitive(data.aws_ssm_parameter.al2023[0].value)
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = concat([aws_security_group.this.id], var.additional_security_group_ids)
  key_name                    = var.key_name
  iam_instance_profile        = var.iam_instance_profile
  associate_public_ip_address = var.create_eip ? null : var.associate_public_ip_address
  user_data                   = var.user_data
  user_data_replace_on_change = var.user_data_replace_on_change
  monitoring                  = var.monitoring

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required" # IMDSv2 only
    http_put_response_hop_limit = 2          # 2 so containers can reach IMDS
  }

  root_block_device {
    volume_size           = var.root_volume_size
    volume_type           = var.root_volume_type
    encrypted             = true
    kms_key_id            = var.root_volume_kms_key_id
    delete_on_termination = true

    tags = merge({ Name = format("%s-root", local.name) }, local.tags)
  }

  tags = merge({ Name = local.name }, local.tags)

  lifecycle {
    # a newer AMI must not recreate a running instance
    ignore_changes = [ami]
  }
}

resource "aws_eip" "this" {
  count = var.create_eip ? 1 : 0

  domain   = "vpc"
  instance = aws_instance.this.id

  tags = merge({ Name = format("%s-eip", local.name) }, local.tags)
}
