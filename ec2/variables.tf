variable "name_prefix" {
  description = "(Required) passed name prefix for my project"
  type        = string
}

variable "instance_name" {
  description = "(Required) Short name of the instance, used in resource names (<name_prefix>-ec2-<instance_name>)"
  type        = string
}

variable "vpc_id" {
  description = "(Required) ID of the VPC where the security group is created"
  type        = string
}

variable "subnet_id" {
  description = "(Required) ID of the subnet where the instance is launched"
  type        = string
}

variable "instance_type" {
  description = "(Optional) Instance type. Use a Free Tier eligible type (e.g. t3.micro) on Free Tier accounts"
  type        = string
  default     = "t3.micro"
}

variable "ami_id" {
  description = "(Optional) AMI ID. When null, the latest Amazon Linux 2023 AMI for the architecture of instance_type is used"
  type        = string
  default     = null
}

variable "architecture" {
  description = "(Optional) CPU architecture used to look up the default AMI: x86_64 or arm64 (use arm64 for t4g/c7g etc.)"
  type        = string
  default     = "x86_64"

  validation {
    condition     = contains(["x86_64", "arm64"], var.architecture)
    error_message = "architecture must be x86_64 or arm64."
  }
}

variable "user_data" {
  description = "(Optional) User data script run on first boot"
  type        = string
  default     = null
}

variable "user_data_replace_on_change" {
  description = "(Optional) Replace the instance when user_data changes. When false, user_data changes are ignored by the running instance"
  type        = bool
  default     = false
}

variable "key_name" {
  description = "(Optional) Name of an existing EC2 key pair. Leave null and use SSM Session Manager instead of SSH"
  type        = string
  default     = null
}

variable "iam_instance_profile" {
  description = "(Optional) Name of an IAM instance profile to attach, e.g. instance_profile_name from the iam module (needs AmazonSSMManagedInstanceCore for Session Manager)"
  type        = string
  default     = null
}

variable "associate_public_ip_address" {
  description = "(Optional) Assign a public IP at launch. Ignored when create_eip is true"
  type        = bool
  default     = false
}

variable "create_eip" {
  description = "(Optional) Create and associate an Elastic IP (stable public address)"
  type        = bool
  default     = false
}

variable "root_volume_size" {
  description = "(Optional) Root volume size in GiB"
  type        = number
  default     = 20
}

variable "root_volume_type" {
  description = "(Optional) Root volume type"
  type        = string
  default     = "gp3"
}

variable "root_volume_kms_key_id" {
  description = "(Optional) KMS key ARN for root volume encryption. Null uses the default aws/ebs key"
  type        = string
  default     = null
}

variable "ingress_rules" {
  description = "(Optional) Ingress rules of the instance security group, keyed by a unique name"
  type = map(object({
    description                  = optional(string, "")
    from_port                    = number
    to_port                      = number
    protocol                     = optional(string, "tcp")
    cidr_ipv4                    = optional(string)
    cidr_ipv6                    = optional(string)
    referenced_security_group_id = optional(string)
  }))
  default = {}
}

variable "additional_security_group_ids" {
  description = "(Optional) Extra security groups attached to the instance"
  type        = list(string)
  default     = []
}

variable "monitoring" {
  description = "(Optional) Enable detailed (1 minute, paid) CloudWatch monitoring"
  type        = bool
  default     = false
}

variable "tags" {
  description = "(Optional) A map of tags to add to all resources"
  type        = map(string)
  default     = {}
}
