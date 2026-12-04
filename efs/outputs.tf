output "file_system_id" {
  description = "ID of the file system, used as the NFS/efs-utils mount source"
  value       = aws_efs_file_system.this.id
}

output "file_system_arn" {
  description = "ARN of the file system"
  value       = aws_efs_file_system.this.arn
}

output "dns_name" {
  description = "DNS name of the file system (<id>.efs.<region>.amazonaws.com)"
  value       = aws_efs_file_system.this.dns_name
}

output "security_group_id" {
  description = "ID of the mount target security group"
  value       = aws_security_group.this.id
}

output "mount_target_ids" {
  description = "IDs of the mount targets"
  value       = aws_efs_mount_target.this[*].id
}

output "access_point_ids" {
  description = "Map of access point name to ID"
  value       = { for k, v in aws_efs_access_point.this : k => v.id }
}

output "access_point_arns" {
  description = "Map of access point name to ARN"
  value       = { for k, v in aws_efs_access_point.this : k => v.arn }
}
