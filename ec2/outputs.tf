output "instance_id" {
  description = "ID of the instance"
  value       = aws_instance.this.id
}

output "instance_arn" {
  description = "ARN of the instance"
  value       = aws_instance.this.arn
}

output "private_ip" {
  description = "Private IP of the instance"
  value       = aws_instance.this.private_ip
}

output "public_ip" {
  description = "Public IP of the instance (the Elastic IP when create_eip is true)"
  value       = try(aws_eip.this[0].public_ip, aws_instance.this.public_ip)
}

output "security_group_id" {
  description = "ID of the instance security group, e.g. to allow it as a source in the RDS module"
  value       = aws_security_group.this.id
}

output "availability_zone" {
  description = "Availability zone of the instance"
  value       = aws_instance.this.availability_zone
}
