variable "name_prefix" {
  description = "(Required) passed name prefix for my project"
  type        = string
}

variable "efs_name" {
  description = "(Required) Short name of the file system, used in resource names (<name_prefix>-efs-<efs_name>)"
  type        = string
}

variable "vpc_id" {
  description = "(Required) ID of the VPC where the security group is created"
  type        = string
}

variable "subnet_ids" {
  description = "(Required) Subnet IDs for mount targets, one target is created per subnet (at most one per availability zone)"
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 1
    error_message = "At least one subnet is required."
  }
}

variable "encrypted" {
  description = "(Optional) Encrypt the file system at rest"
  type        = bool
  default     = true
}

variable "kms_key_id" {
  description = "(Optional) KMS key ARN for encryption. Null uses the default aws/elasticfilesystem key"
  type        = string
  default     = null
}

variable "performance_mode" {
  description = "(Optional) generalPurpose or maxIO"
  type        = string
  default     = "generalPurpose"
}

variable "throughput_mode" {
  description = "(Optional) bursting (cheapest, fits small sites), elastic or provisioned"
  type        = string
  default     = "bursting"

  validation {
    condition     = contains(["bursting", "elastic", "provisioned"], var.throughput_mode)
    error_message = "throughput_mode must be bursting, elastic or provisioned."
  }
}

variable "provisioned_throughput_in_mibps" {
  description = "(Optional) Throughput in MiB/s, only used when throughput_mode is provisioned"
  type        = number
  default     = null
}

variable "transition_to_ia" {
  description = "(Optional) Move files not accessed for this long to Infrequent Access, e.g. AFTER_30_DAYS. Null disables lifecycle management"
  type        = string
  default     = null
}

variable "enable_backup" {
  description = "(Optional) Enable automatic backups with AWS Backup"
  type        = bool
  default     = true
}

variable "allowed_security_group_ids" {
  description = "(Optional) Security groups allowed to mount the file system on NFS port 2049 (e.g. security_group_id of the ec2 module)"
  type        = list(string)
  default     = []
}

variable "allowed_cidr_blocks" {
  description = "(Optional) IPv4 CIDR blocks allowed to mount the file system"
  type        = list(string)
  default     = []
}

variable "access_points" {
  description = "(Optional) Access points keyed by name. Each one pins a root path and the POSIX user (e.g. uid/gid 33 for www-data)"
  type = map(object({
    path        = string
    uid         = number
    gid         = number
    permissions = optional(string, "0755")
  }))
  default = {}
}

variable "tags" {
  description = "(Optional) A map of tags to add to all resources"
  type        = map(string)
  default     = {}
}
