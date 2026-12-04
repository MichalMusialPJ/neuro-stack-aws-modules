# Scheduler

Terraform module for an EventBridge Scheduler schedule that invokes a Lambda function on a cron or rate expression.

- name: `<name_prefix>-schedule-<schedule_name>`
- creates the role the scheduler assumes, limited to invoking the given function
- no automatic retries (a failed run is reported by the function itself, not repeated blindly)
- `enabled = false` keeps the schedule defined but paused

## Usage

```hcl
module "daily" {
  source = "../neuro-stack-aws-modules/scheduler"

  name_prefix         = "cms"
  schedule_name       = "backup"
  schedule_expression = "cron(0 3 * * ? *)"
  target_arn          = module.backup_lambda.function_arn
  input               = jsonencode({ action = "backup" })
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
| [aws_iam_role.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy.invoke](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_scheduler_schedule.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/scheduler_schedule) | resource |
| [aws_iam_policy_document.assume](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.invoke](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_enabled"></a> [enabled](#input\_enabled) | (Optional) Whether the schedule is active | `bool` | `true` | no |
| <a name="input_input"></a> [input](#input\_input) | (Optional) JSON event passed to the function | `string` | `"{}"` | no |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | (Required) passed name prefix for my project | `string` | n/a | yes |
| <a name="input_schedule_expression"></a> [schedule\_expression](#input\_schedule\_expression) | (Required) cron(...) or rate(...) expression, e.g. cron(0 3 * * ? *) | `string` | n/a | yes |
| <a name="input_schedule_name"></a> [schedule\_name](#input\_schedule\_name) | (Required) Short name of the schedule, used in resource names (<name\_prefix>-schedule-<schedule\_name>) | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | (Optional) A map of tags to add to all resources | `map(string)` | `{}` | no |
| <a name="input_target_arn"></a> [target\_arn](#input\_target\_arn) | (Required) ARN of the Lambda function to invoke | `string` | n/a | yes |
| <a name="input_timezone"></a> [timezone](#input\_timezone) | (Optional) IANA time zone the cron expression is evaluated in | `string` | `"Europe/Warsaw"` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_role_arn"></a> [role\_arn](#output\_role\_arn) | ARN of the role EventBridge Scheduler assumes to invoke the target |
| <a name="output_schedule_arn"></a> [schedule\_arn](#output\_schedule\_arn) | ARN of the schedule |
| <a name="output_schedule_name"></a> [schedule\_name](#output\_schedule\_name) | Name of the schedule |
<!-- END_TF_DOCS -->
