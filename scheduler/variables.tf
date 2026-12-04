variable "name_prefix" {
  description = "(Required) passed name prefix for my project"
  type        = string
}

variable "schedule_name" {
  description = "(Required) Short name of the schedule, used in resource names (<name_prefix>-schedule-<schedule_name>)"
  type        = string
}

variable "schedule_expression" {
  description = "(Required) cron(...) or rate(...) expression, e.g. cron(0 3 * * ? *)"
  type        = string
}

variable "timezone" {
  description = "(Optional) IANA time zone the cron expression is evaluated in"
  type        = string
  default     = "Europe/Warsaw"
}

variable "target_arn" {
  description = "(Required) ARN of the Lambda function to invoke"
  type        = string
}

variable "input" {
  description = "(Optional) JSON event passed to the function"
  type        = string
  default     = "{}"
}

variable "enabled" {
  description = "(Optional) Whether the schedule is active"
  type        = bool
  default     = true
}

variable "tags" {
  description = "(Optional) A map of tags to add to all resources"
  type        = map(string)
  default     = {}
}
