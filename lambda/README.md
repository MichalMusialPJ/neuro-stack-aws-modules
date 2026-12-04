# Lambda

Terraform module for a Lambda function built from a local directory: zip, execution role with logging, CloudWatch log group with retention and optional invoke permissions.

- name: `<name_prefix>-lambda-<function_name>`
- the code directory is zipped on plan (`archive` provider) and redeployed when files change
- extra permissions go in `policy_json`, trigger permissions in `invoke_principals`
- not placed in a VPC (functions that call AWS APIs only do not need it)

## Usage

```hcl
module "hello" {
  source = "../neuro-stack-aws-modules/lambda"

  name_prefix   = "cms"
  function_name = "hello"
  source_dir    = "${path.module}/lambda/hello"

  environment_variables = { LOG_LEVEL = "INFO" }
}
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.14 |
| <a name="requirement_archive"></a> [archive](#requirement\_archive) | >= 2.4 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.38 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_archive"></a> [archive](#provider\_archive) | >= 2.4 |
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 6.38 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [aws_cloudwatch_log_group.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_log_group) | resource |
| [aws_iam_role.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy.logs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_lambda_function.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lambda_function) | resource |
| [aws_lambda_permission.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lambda_permission) | resource |
| [archive_file.this](https://registry.terraform.io/providers/hashicorp/archive/latest/docs/data-sources/file) | data source |
| [aws_iam_policy_document.assume](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.logs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_architecture"></a> [architecture](#input\_architecture) | (Optional) x86\_64 or arm64 | `string` | `"arm64"` | no |
| <a name="input_description"></a> [description](#input\_description) | (Optional) What the function does | `string` | `null` | no |
| <a name="input_environment_variables"></a> [environment\_variables](#input\_environment\_variables) | (Optional) Environment variables of the function. Do not put secrets here | `map(string)` | `{}` | no |
| <a name="input_function_name"></a> [function\_name](#input\_function\_name) | (Required) Short name of the function, used in resource names (<name\_prefix>-lambda-<function\_name>) | `string` | n/a | yes |
| <a name="input_handler"></a> [handler](#input\_handler) | (Optional) Entry point, <file>.<function> | `string` | `"handler.handler"` | no |
| <a name="input_invoke_principals"></a> [invoke\_principals](#input\_invoke\_principals) | (Optional) Services allowed to invoke the function, keyed by statement id. source\_arn limits who can call it (e.g. the ARN of a scheduler schedule) | <pre>map(object({<br/>    principal  = string<br/>    source_arn = optional(string)<br/>  }))</pre> | `{}` | no |
| <a name="input_log_retention_days"></a> [log\_retention\_days](#input\_log\_retention\_days) | (Optional) Retention of the CloudWatch log group in days | `number` | `30` | no |
| <a name="input_memory_size"></a> [memory\_size](#input\_memory\_size) | (Optional) Memory in MB | `number` | `128` | no |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | (Required) passed name prefix for my project | `string` | n/a | yes |
| <a name="input_policy_json"></a> [policy\_json](#input\_policy\_json) | (Optional) JSON of an inline IAM policy attached to the function role (logging permissions are always included) | `string` | `null` | no |
| <a name="input_runtime"></a> [runtime](#input\_runtime) | (Optional) Lambda runtime | `string` | `"python3.13"` | no |
| <a name="input_source_dir"></a> [source\_dir](#input\_source\_dir) | (Required) Directory with the function code, zipped on plan. The zip is rebuilt when any file in it changes | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | (Optional) A map of tags to add to all resources | `map(string)` | `{}` | no |
| <a name="input_timeout"></a> [timeout](#input\_timeout) | (Optional) Timeout in seconds (max 900) | `number` | `30` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_function_arn"></a> [function\_arn](#output\_function\_arn) | ARN of the function |
| <a name="output_function_name"></a> [function\_name](#output\_function\_name) | Name of the function |
| <a name="output_log_group_name"></a> [log\_group\_name](#output\_log\_group\_name) | Name of the CloudWatch log group |
| <a name="output_role_arn"></a> [role\_arn](#output\_role\_arn) | ARN of the function execution role |
| <a name="output_role_name"></a> [role\_name](#output\_role\_name) | Name of the function execution role |
<!-- END_TF_DOCS -->
