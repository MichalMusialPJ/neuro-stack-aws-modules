variable "name_prefix" {
  description = "(Required) passed name prefix for my project"
  type        = string
}

variable "function_name" {
  description = "(Required) Short name of the function, used in resource names (<name_prefix>-lambda-<function_name>)"
  type        = string
}

variable "source_dir" {
  description = "(Required) Directory with the function code, zipped on plan. The zip is rebuilt when any file in it changes"
  type        = string
}

variable "handler" {
  description = "(Optional) Entry point, <file>.<function>"
  type        = string
  default     = "handler.handler"
}

variable "runtime" {
  description = "(Optional) Lambda runtime"
  type        = string
  default     = "python3.13"
}

variable "architecture" {
  description = "(Optional) x86_64 or arm64"
  type        = string
  default     = "arm64"

  validation {
    condition     = contains(["x86_64", "arm64"], var.architecture)
    error_message = "architecture must be x86_64 or arm64."
  }
}

variable "description" {
  description = "(Optional) What the function does"
  type        = string
  default     = null
}

variable "timeout" {
  description = "(Optional) Timeout in seconds (max 900)"
  type        = number
  default     = 30
}

variable "memory_size" {
  description = "(Optional) Memory in MB"
  type        = number
  default     = 128
}

variable "environment_variables" {
  description = "(Optional) Environment variables of the function. Do not put secrets here"
  type        = map(string)
  default     = {}
}

variable "policy_json" {
  description = "(Optional) JSON of an inline IAM policy attached to the function role (logging permissions are always included)"
  type        = string
  default     = null
}

variable "log_retention_days" {
  description = "(Optional) Retention of the CloudWatch log group in days"
  type        = number
  default     = 30
}

variable "invoke_principals" {
  description = "(Optional) Services allowed to invoke the function, keyed by statement id. source_arn limits who can call it (e.g. the ARN of a scheduler schedule)"
  type = map(object({
    principal  = string
    source_arn = optional(string)
  }))
  default = {}
}

variable "tags" {
  description = "(Optional) A map of tags to add to all resources"
  type        = map(string)
  default     = {}
}
