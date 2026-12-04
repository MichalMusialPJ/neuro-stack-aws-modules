variable "name_prefix" {
  description = "(Required) passed name prefix for my project"
  type        = string
}

variable "db_name" {
  description = "(Required) Short name of the database instance, used in resource names (<name_prefix>-rds-<db_name>)"
  type        = string
}

variable "vpc_id" {
  description = "(Required) ID of the VPC where the security group is created"
  type        = string
}

variable "subnet_ids" {
  description = "(Required) Subnet IDs for the DB subnet group. RDS requires subnets in at least two availability zones"
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 2
    error_message = "RDS requires at least two subnets in different availability zones."
  }
}

variable "engine" {
  description = "(Optional) Database engine"
  type        = string
  default     = "mysql"
}

variable "engine_version" {
  description = "(Optional) Engine version, e.g. 8.0 (a major or major.minor value lets RDS pick the latest minor)"
  type        = string
  default     = "8.0"
}

variable "instance_class" {
  description = "(Optional) Instance class. Use a Free Tier eligible class (db.t3.micro, db.t4g.micro) on Free Tier accounts"
  type        = string
  default     = "db.t4g.micro"
}

variable "allocated_storage" {
  description = "(Optional) Allocated storage in GiB (Free Tier covers up to 20)"
  type        = number
  default     = 20
}

variable "max_allocated_storage" {
  description = "(Optional) Upper limit for storage autoscaling in GiB. 0 disables autoscaling"
  type        = number
  default     = 0
}

variable "storage_type" {
  description = "(Optional) Storage type"
  type        = string
  default     = "gp3"
}

variable "storage_kms_key_id" {
  description = "(Optional) KMS key ARN for storage encryption. Null uses the default aws/rds key"
  type        = string
  default     = null
}

variable "database_name" {
  description = "(Optional) Name of the initial database created in the instance"
  type        = string
  default     = null
}

variable "username" {
  description = "(Optional) Master username"
  type        = string
  default     = "admin"
}

variable "manage_master_user_password" {
  description = "(Optional) Let RDS manage the master password in AWS Secrets Manager (paid, ~0.40 USD/month). When false, password must be set"
  type        = bool
  default     = false
}

variable "password" {
  description = "(Optional) Master password, required when manage_master_user_password is false. It is stored in the Terraform state, so protect the state"
  type        = string
  default     = null
  sensitive   = true
}

variable "port" {
  description = "(Optional) Database port"
  type        = number
  default     = 3306
}

variable "allowed_security_group_ids" {
  description = "(Optional) Security groups allowed to connect to the database port (e.g. security_group_id of the ec2 module)"
  type        = list(string)
  default     = []
}

variable "allowed_cidr_blocks" {
  description = "(Optional) IPv4 CIDR blocks allowed to connect to the database port"
  type        = list(string)
  default     = []
}

variable "publicly_accessible" {
  description = "(Optional) Whether the instance gets a public address"
  type        = bool
  default     = false
}

variable "multi_az" {
  description = "(Optional) Multi-AZ deployment (not covered by Free Tier)"
  type        = bool
  default     = false
}

variable "backup_retention_period" {
  description = "(Optional) Days to keep automated backups (0 disables them)"
  type        = number
  default     = 7
}

variable "backup_window" {
  description = "(Optional) Daily UTC backup window, e.g. 02:00-03:00. Null lets RDS choose"
  type        = string
  default     = null
}

variable "maintenance_window" {
  description = "(Optional) Weekly UTC maintenance window, e.g. sun:04:00-sun:05:00. Null lets RDS choose"
  type        = string
  default     = null
}

variable "auto_minor_version_upgrade" {
  description = "(Optional) Apply minor engine upgrades automatically"
  type        = bool
  default     = true
}

variable "parameter_group_family" {
  description = "(Optional) Family of a custom parameter group, e.g. mysql8.0. Null uses the default group"
  type        = string
  default     = null
}

variable "parameters" {
  description = "(Optional) Parameters of the custom parameter group (requires parameter_group_family)"
  type = list(object({
    name         = string
    value        = string
    apply_method = optional(string, "immediate")
  }))
  default = []
}

variable "deletion_protection" {
  description = "(Optional) Protect the instance from deletion. Disable before terraform destroy"
  type        = bool
  default     = true
}

variable "skip_final_snapshot" {
  description = "(Optional) Skip the final snapshot on deletion"
  type        = bool
  default     = false
}

variable "apply_immediately" {
  description = "(Optional) Apply modifications immediately instead of in the next maintenance window"
  type        = bool
  default     = false
}

variable "tags" {
  description = "(Optional) A map of tags to add to all resources"
  type        = map(string)
  default     = {}
}
