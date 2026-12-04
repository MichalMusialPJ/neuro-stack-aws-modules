# EC2

Terraform module for a single EC2 instance with its own security group. Defaults are tuned for a small, cheap host:

- latest Amazon Linux 2023 AMI (resolved from the public SSM parameter; later AMI releases never recreate the instance)
- encrypted gp3 root volume, IMDSv2 only
- no SSH by default: attach an instance profile with `AmazonSSMManagedInstanceCore` (e.g. from the [`iam`](../iam) module) and use Session Manager
- optional Elastic IP (`create_eip`)
- ingress rules as a map, egress open

Naming: `<name_prefix>-ec2-<instance_name>`.

## Usage

```hcl
module "ec2_role" {
  source = "../neuro-stack-aws-modules/iam"

  name_prefix             = "cms"
  role_name               = "wordpress"
  service_principals      = ["ec2.amazonaws.com"]
  create_instance_profile = true
  managed_policy_arns     = ["arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"]
}

module "wordpress" {
  source = "../neuro-stack-aws-modules/ec2"

  name_prefix          = "cms"
  instance_name        = "wordpress"
  vpc_id               = module.network.vpc_id
  subnet_id            = module.network.public_subnet_ids[0]
  instance_type        = "t3.micro"
  create_eip           = true
  iam_instance_profile = module.ec2_role.instance_profile_name

  ingress_rules = {
    http  = { from_port = 80, to_port = 80, cidr_ipv4 = "0.0.0.0/0" }
    https = { from_port = 443, to_port = 443, cidr_ipv4 = "0.0.0.0/0" }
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
| [aws_eip.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eip) | resource |
| [aws_instance.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/instance) | resource |
| [aws_security_group.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group) | resource |
| [aws_vpc_security_group_egress_rule.all](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_security_group_egress_rule) | resource |
| [aws_vpc_security_group_ingress_rule.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_security_group_ingress_rule) | resource |
| [aws_ssm_parameter.al2023](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/ssm_parameter) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_additional_security_group_ids"></a> [additional\_security\_group\_ids](#input\_additional\_security\_group\_ids) | (Optional) Extra security groups attached to the instance | `list(string)` | `[]` | no |
| <a name="input_ami_id"></a> [ami\_id](#input\_ami\_id) | (Optional) AMI ID. When null, the latest Amazon Linux 2023 AMI for the architecture of instance\_type is used | `string` | `null` | no |
| <a name="input_architecture"></a> [architecture](#input\_architecture) | (Optional) CPU architecture used to look up the default AMI: x86\_64 or arm64 (use arm64 for t4g/c7g etc.) | `string` | `"x86_64"` | no |
| <a name="input_associate_public_ip_address"></a> [associate\_public\_ip\_address](#input\_associate\_public\_ip\_address) | (Optional) Assign a public IP at launch. Ignored when create\_eip is true | `bool` | `false` | no |
| <a name="input_create_eip"></a> [create\_eip](#input\_create\_eip) | (Optional) Create and associate an Elastic IP (stable public address) | `bool` | `false` | no |
| <a name="input_iam_instance_profile"></a> [iam\_instance\_profile](#input\_iam\_instance\_profile) | (Optional) Name of an IAM instance profile to attach, e.g. instance\_profile\_name from the iam module (needs AmazonSSMManagedInstanceCore for Session Manager) | `string` | `null` | no |
| <a name="input_ingress_rules"></a> [ingress\_rules](#input\_ingress\_rules) | (Optional) Ingress rules of the instance security group, keyed by a unique name | <pre>map(object({<br/>    description                  = optional(string, "")<br/>    from_port                    = number<br/>    to_port                      = number<br/>    protocol                     = optional(string, "tcp")<br/>    cidr_ipv4                    = optional(string)<br/>    cidr_ipv6                    = optional(string)<br/>    referenced_security_group_id = optional(string)<br/>  }))</pre> | `{}` | no |
| <a name="input_instance_name"></a> [instance\_name](#input\_instance\_name) | (Required) Short name of the instance, used in resource names (<name\_prefix>-ec2-<instance\_name>) | `string` | n/a | yes |
| <a name="input_instance_type"></a> [instance\_type](#input\_instance\_type) | (Optional) Instance type. Use a Free Tier eligible type (e.g. t3.micro) on Free Tier accounts | `string` | `"t3.micro"` | no |
| <a name="input_key_name"></a> [key\_name](#input\_key\_name) | (Optional) Name of an existing EC2 key pair. Leave null and use SSM Session Manager instead of SSH | `string` | `null` | no |
| <a name="input_monitoring"></a> [monitoring](#input\_monitoring) | (Optional) Enable detailed (1 minute, paid) CloudWatch monitoring | `bool` | `false` | no |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | (Required) passed name prefix for my project | `string` | n/a | yes |
| <a name="input_root_volume_kms_key_id"></a> [root\_volume\_kms\_key\_id](#input\_root\_volume\_kms\_key\_id) | (Optional) KMS key ARN for root volume encryption. Null uses the default aws/ebs key | `string` | `null` | no |
| <a name="input_root_volume_size"></a> [root\_volume\_size](#input\_root\_volume\_size) | (Optional) Root volume size in GiB | `number` | `20` | no |
| <a name="input_root_volume_type"></a> [root\_volume\_type](#input\_root\_volume\_type) | (Optional) Root volume type | `string` | `"gp3"` | no |
| <a name="input_subnet_id"></a> [subnet\_id](#input\_subnet\_id) | (Required) ID of the subnet where the instance is launched | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | (Optional) A map of tags to add to all resources | `map(string)` | `{}` | no |
| <a name="input_user_data"></a> [user\_data](#input\_user\_data) | (Optional) User data script run on first boot | `string` | `null` | no |
| <a name="input_user_data_replace_on_change"></a> [user\_data\_replace\_on\_change](#input\_user\_data\_replace\_on\_change) | (Optional) Replace the instance when user\_data changes. When false, user\_data changes are ignored by the running instance | `bool` | `false` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | (Required) ID of the VPC where the security group is created | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_availability_zone"></a> [availability\_zone](#output\_availability\_zone) | Availability zone of the instance |
| <a name="output_instance_arn"></a> [instance\_arn](#output\_instance\_arn) | ARN of the instance |
| <a name="output_instance_id"></a> [instance\_id](#output\_instance\_id) | ID of the instance |
| <a name="output_private_ip"></a> [private\_ip](#output\_private\_ip) | Private IP of the instance |
| <a name="output_public_ip"></a> [public\_ip](#output\_public\_ip) | Public IP of the instance (the Elastic IP when create\_eip is true) |
| <a name="output_security_group_id"></a> [security\_group\_id](#output\_security\_group\_id) | ID of the instance security group, e.g. to allow it as a source in the RDS module |
<!-- END_TF_DOCS -->
