# EFS

Terraform module for an encrypted EFS file system with mount targets, a security group on NFS (2049) and optional access points. Data survives instance replacement and can be shared by many hosts (EC2 now, ECS/Fargate later).

- encrypted at rest, `bursting` throughput by default (cheapest for small sites), automatic backups on
- one mount target per subnet in `subnet_ids` (pass one subnet per AZ)
- access granted per security group or CIDR (`allowed_security_group_ids`, `allowed_cidr_blocks`)
- optional access points that pin the root path and POSIX user (e.g. uid/gid 33 for `www-data`)

Naming: `<name_prefix>-efs-<efs_name>`. Mounting from the instance needs `amazon-efs-utils` (`dnf install -y amazon-efs-utils` on Amazon Linux 2023), then `mount -t efs -o tls <file_system_id>:/ /mnt/efs`.

## Usage

```hcl
module "uploads" {
  source = "../neuro-stack-aws-modules/efs"

  name_prefix = "cms"
  efs_name    = "wordpress"
  vpc_id      = module.network.vpc_id
  subnet_ids  = module.network.public_subnet_ids

  allowed_security_group_ids = [module.wordpress.security_group_id]

  access_points = {
    uploads = { path = "/uploads", uid = 33, gid = 33 }
  }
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
| [aws_efs_access_point.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/efs_access_point) | resource |
| [aws_efs_backup_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/efs_backup_policy) | resource |
| [aws_efs_file_system.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/efs_file_system) | resource |
| [aws_efs_mount_target.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/efs_mount_target) | resource |
| [aws_security_group.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group) | resource |
| [aws_vpc_security_group_ingress_rule.from_cidr](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_security_group_ingress_rule) | resource |
| [aws_vpc_security_group_ingress_rule.from_security_group](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_security_group_ingress_rule) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_access_points"></a> [access\_points](#input\_access\_points) | (Optional) Access points keyed by name. Each one pins a root path and the POSIX user (e.g. uid/gid 33 for www-data) | <pre>map(object({<br/>    path        = string<br/>    uid         = number<br/>    gid         = number<br/>    permissions = optional(string, "0755")<br/>  }))</pre> | `{}` | no |
| <a name="input_allowed_cidr_blocks"></a> [allowed\_cidr\_blocks](#input\_allowed\_cidr\_blocks) | (Optional) IPv4 CIDR blocks allowed to mount the file system | `list(string)` | `[]` | no |
| <a name="input_allowed_security_group_ids"></a> [allowed\_security\_group\_ids](#input\_allowed\_security\_group\_ids) | (Optional) Security groups allowed to mount the file system on NFS port 2049 (e.g. security\_group\_id of the ec2 module) | `list(string)` | `[]` | no |
| <a name="input_efs_name"></a> [efs\_name](#input\_efs\_name) | (Required) Short name of the file system, used in resource names (<name\_prefix>-efs-<efs\_name>) | `string` | n/a | yes |
| <a name="input_enable_backup"></a> [enable\_backup](#input\_enable\_backup) | (Optional) Enable automatic backups with AWS Backup | `bool` | `true` | no |
| <a name="input_encrypted"></a> [encrypted](#input\_encrypted) | (Optional) Encrypt the file system at rest | `bool` | `true` | no |
| <a name="input_kms_key_id"></a> [kms\_key\_id](#input\_kms\_key\_id) | (Optional) KMS key ARN for encryption. Null uses the default aws/elasticfilesystem key | `string` | `null` | no |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | (Required) passed name prefix for my project | `string` | n/a | yes |
| <a name="input_performance_mode"></a> [performance\_mode](#input\_performance\_mode) | (Optional) generalPurpose or maxIO | `string` | `"generalPurpose"` | no |
| <a name="input_provisioned_throughput_in_mibps"></a> [provisioned\_throughput\_in\_mibps](#input\_provisioned\_throughput\_in\_mibps) | (Optional) Throughput in MiB/s, only used when throughput\_mode is provisioned | `number` | `null` | no |
| <a name="input_subnet_ids"></a> [subnet\_ids](#input\_subnet\_ids) | (Required) Subnet IDs for mount targets, one target is created per subnet (at most one per availability zone) | `list(string)` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | (Optional) A map of tags to add to all resources | `map(string)` | `{}` | no |
| <a name="input_throughput_mode"></a> [throughput\_mode](#input\_throughput\_mode) | (Optional) bursting (cheapest, fits small sites), elastic or provisioned | `string` | `"bursting"` | no |
| <a name="input_transition_to_ia"></a> [transition\_to\_ia](#input\_transition\_to\_ia) | (Optional) Move files not accessed for this long to Infrequent Access, e.g. AFTER\_30\_DAYS. Null disables lifecycle management | `string` | `null` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | (Required) ID of the VPC where the security group is created | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_access_point_arns"></a> [access\_point\_arns](#output\_access\_point\_arns) | Map of access point name to ARN |
| <a name="output_access_point_ids"></a> [access\_point\_ids](#output\_access\_point\_ids) | Map of access point name to ID |
| <a name="output_dns_name"></a> [dns\_name](#output\_dns\_name) | DNS name of the file system (<id>.efs.<region>.amazonaws.com) |
| <a name="output_file_system_arn"></a> [file\_system\_arn](#output\_file\_system\_arn) | ARN of the file system |
| <a name="output_file_system_id"></a> [file\_system\_id](#output\_file\_system\_id) | ID of the file system, used as the NFS/efs-utils mount source |
| <a name="output_mount_target_ids"></a> [mount\_target\_ids](#output\_mount\_target\_ids) | IDs of the mount targets |
| <a name="output_security_group_id"></a> [security\_group\_id](#output\_security\_group\_id) | ID of the mount target security group |
<!-- END_TF_DOCS -->
