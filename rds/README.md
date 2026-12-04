# RDS

Terraform module for a single RDS instance (MySQL by default) with its own DB subnet group and security group. Defaults suit a small, cheap setup:

- `db.t4g.micro`, 20 GiB gp3, single-AZ (all Free Tier friendly), encrypted storage
- private by default (`publicly_accessible = false`); access is granted per security group or CIDR
- 7 days of automated backups, deletion protection on, final snapshot on delete
- master password from `password` (kept in state) or managed by RDS in Secrets Manager (`manage_master_user_password`, paid)

Naming: `<name_prefix>-rds-<db_name>`.

## Usage

```hcl
module "database" {
  source = "../neuro-stack-aws-modules/rds"

  name_prefix   = "cms"
  db_name       = "wordpress"
  vpc_id        = module.network.vpc_id
  subnet_ids    = module.network.private_subnet_ids
  database_name = "wordpress"
  username      = "wordpress"
  password      = var.db_password

  allowed_security_group_ids = [module.wordpress.security_group_id]
}
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.14 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.38 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 6.38 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [aws_db_instance.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/db_instance) | resource |
| [aws_db_parameter_group.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/db_parameter_group) | resource |
| [aws_db_subnet_group.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/db_subnet_group) | resource |
| [aws_security_group.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group) | resource |
| [aws_vpc_security_group_ingress_rule.from_cidr](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_security_group_ingress_rule) | resource |
| [aws_vpc_security_group_ingress_rule.from_security_group](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_security_group_ingress_rule) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_allocated_storage"></a> [allocated\_storage](#input\_allocated\_storage) | (Optional) Allocated storage in GiB (Free Tier covers up to 20) | `number` | `20` | no |
| <a name="input_allowed_cidr_blocks"></a> [allowed\_cidr\_blocks](#input\_allowed\_cidr\_blocks) | (Optional) IPv4 CIDR blocks allowed to connect to the database port | `list(string)` | `[]` | no |
| <a name="input_allowed_security_group_ids"></a> [allowed\_security\_group\_ids](#input\_allowed\_security\_group\_ids) | (Optional) Security groups allowed to connect to the database port (e.g. security\_group\_id of the ec2 module) | `list(string)` | `[]` | no |
| <a name="input_apply_immediately"></a> [apply\_immediately](#input\_apply\_immediately) | (Optional) Apply modifications immediately instead of in the next maintenance window | `bool` | `false` | no |
| <a name="input_auto_minor_version_upgrade"></a> [auto\_minor\_version\_upgrade](#input\_auto\_minor\_version\_upgrade) | (Optional) Apply minor engine upgrades automatically | `bool` | `true` | no |
| <a name="input_backup_retention_period"></a> [backup\_retention\_period](#input\_backup\_retention\_period) | (Optional) Days to keep automated backups (0 disables them) | `number` | `7` | no |
| <a name="input_backup_window"></a> [backup\_window](#input\_backup\_window) | (Optional) Daily UTC backup window, e.g. 02:00-03:00. Null lets RDS choose | `string` | `null` | no |
| <a name="input_database_name"></a> [database\_name](#input\_database\_name) | (Optional) Name of the initial database created in the instance | `string` | `null` | no |
| <a name="input_db_name"></a> [db\_name](#input\_db\_name) | (Required) Short name of the database instance, used in resource names (<name\_prefix>-rds-<db\_name>) | `string` | n/a | yes |
| <a name="input_deletion_protection"></a> [deletion\_protection](#input\_deletion\_protection) | (Optional) Protect the instance from deletion. Disable before terraform destroy | `bool` | `true` | no |
| <a name="input_engine"></a> [engine](#input\_engine) | (Optional) Database engine | `string` | `"mysql"` | no |
| <a name="input_engine_version"></a> [engine\_version](#input\_engine\_version) | (Optional) Engine version, e.g. 8.0 (a major or major.minor value lets RDS pick the latest minor) | `string` | `"8.0"` | no |
| <a name="input_instance_class"></a> [instance\_class](#input\_instance\_class) | (Optional) Instance class. Use a Free Tier eligible class (db.t3.micro, db.t4g.micro) on Free Tier accounts | `string` | `"db.t4g.micro"` | no |
| <a name="input_maintenance_window"></a> [maintenance\_window](#input\_maintenance\_window) | (Optional) Weekly UTC maintenance window, e.g. sun:04:00-sun:05:00. Null lets RDS choose | `string` | `null` | no |
| <a name="input_manage_master_user_password"></a> [manage\_master\_user\_password](#input\_manage\_master\_user\_password) | (Optional) Let RDS manage the master password in AWS Secrets Manager (paid, ~0.40 USD/month). When false, password must be set | `bool` | `false` | no |
| <a name="input_max_allocated_storage"></a> [max\_allocated\_storage](#input\_max\_allocated\_storage) | (Optional) Upper limit for storage autoscaling in GiB. 0 disables autoscaling | `number` | `0` | no |
| <a name="input_multi_az"></a> [multi\_az](#input\_multi\_az) | (Optional) Multi-AZ deployment (not covered by Free Tier) | `bool` | `false` | no |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | (Required) passed name prefix for my project | `string` | n/a | yes |
| <a name="input_parameter_group_family"></a> [parameter\_group\_family](#input\_parameter\_group\_family) | (Optional) Family of a custom parameter group, e.g. mysql8.0. Null uses the default group | `string` | `null` | no |
| <a name="input_parameters"></a> [parameters](#input\_parameters) | (Optional) Parameters of the custom parameter group (requires parameter\_group\_family) | <pre>list(object({<br/>    name         = string<br/>    value        = string<br/>    apply_method = optional(string, "immediate")<br/>  }))</pre> | `[]` | no |
| <a name="input_password"></a> [password](#input\_password) | (Optional) Master password, required when manage\_master\_user\_password is false. It is stored in the Terraform state, so protect the state | `string` | `null` | no |
| <a name="input_port"></a> [port](#input\_port) | (Optional) Database port | `number` | `3306` | no |
| <a name="input_publicly_accessible"></a> [publicly\_accessible](#input\_publicly\_accessible) | (Optional) Whether the instance gets a public address | `bool` | `false` | no |
| <a name="input_skip_final_snapshot"></a> [skip\_final\_snapshot](#input\_skip\_final\_snapshot) | (Optional) Skip the final snapshot on deletion | `bool` | `false` | no |
| <a name="input_storage_kms_key_id"></a> [storage\_kms\_key\_id](#input\_storage\_kms\_key\_id) | (Optional) KMS key ARN for storage encryption. Null uses the default aws/rds key | `string` | `null` | no |
| <a name="input_storage_type"></a> [storage\_type](#input\_storage\_type) | (Optional) Storage type | `string` | `"gp3"` | no |
| <a name="input_subnet_ids"></a> [subnet\_ids](#input\_subnet\_ids) | (Required) Subnet IDs for the DB subnet group. RDS requires subnets in at least two availability zones | `list(string)` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | (Optional) A map of tags to add to all resources | `map(string)` | `{}` | no |
| <a name="input_username"></a> [username](#input\_username) | (Optional) Master username | `string` | `"admin"` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | (Required) ID of the VPC where the security group is created | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_address"></a> [address](#output\_address) | Hostname of the DB instance (without port) |
| <a name="output_database_name"></a> [database\_name](#output\_database\_name) | Name of the initial database |
| <a name="output_db_instance_arn"></a> [db\_instance\_arn](#output\_db\_instance\_arn) | ARN of the DB instance |
| <a name="output_db_instance_id"></a> [db\_instance\_id](#output\_db\_instance\_id) | Identifier of the DB instance |
| <a name="output_db_subnet_group_name"></a> [db\_subnet\_group\_name](#output\_db\_subnet\_group\_name) | Name of the DB subnet group |
| <a name="output_endpoint"></a> [endpoint](#output\_endpoint) | Connection endpoint (address:port) |
| <a name="output_master_user_secret_arn"></a> [master\_user\_secret\_arn](#output\_master\_user\_secret\_arn) | ARN of the Secrets Manager secret holding the master password, when manage\_master\_user\_password is true |
| <a name="output_port"></a> [port](#output\_port) | Database port |
| <a name="output_security_group_id"></a> [security\_group\_id](#output\_security\_group\_id) | ID of the database security group |
| <a name="output_username"></a> [username](#output\_username) | Master username |
<!-- END_TF_DOCS -->
