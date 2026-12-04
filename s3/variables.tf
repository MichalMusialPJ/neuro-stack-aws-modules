variable "name_prefix" {
  description = "(Required) passed name prefix for my project"
  type        = string
}

variable "bucket_name" {
  description = "(Required) Short name of the bucket, used in the bucket name (<name_prefix>-s3-<bucket_name>-<account_id>)"
  type        = string
}

variable "versioning_enabled" {
  description = "(Optional) Keep previous versions of overwritten or deleted objects"
  type        = bool
  default     = true
}

variable "kms_key_arn" {
  description = "(Optional) KMS key ARN for default encryption. Null uses SSE-S3 (AES256)"
  type        = string
  default     = null
}

variable "lifecycle_rules" {
  description = "(Optional) Lifecycle rules keyed by rule id. prefix limits a rule to a key prefix (empty means the whole bucket), expiration_days deletes current objects, noncurrent_expiration_days deletes old versions, transition_to_ia_days moves objects to STANDARD_IA"
  type = map(object({
    prefix                     = optional(string, "")
    expiration_days            = optional(number)
    noncurrent_expiration_days = optional(number)
    transition_to_ia_days      = optional(number)
  }))
  default = {}
}

variable "force_destroy" {
  description = "(Optional) Allow terraform to delete the bucket even when it contains objects"
  type        = bool
  default     = false
}

variable "tags" {
  description = "(Optional) A map of tags to add to all resources"
  type        = map(string)
  default     = {}
}
