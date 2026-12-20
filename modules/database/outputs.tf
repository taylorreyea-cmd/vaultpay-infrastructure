output "db_endpoint" {
  description = "RDS instance hostname/endpoint"
  value       = aws_db_instance.main.address
}

output "db_port" {
  description = "RDS database port"
  value       = aws_db_instance.main.port
}

output "db_name" {
  description = "RDS database name"
  value       = aws_db_instance.main.db_name
}

output "db_security_group_id" {
  description = "RDS security group ID"
  value       = aws_security_group.rds.id
}

output "db_master_secret_arn" {
  description = "ARN of the AWS Secrets Manager secret storing the master password"
  value       = aws_db_instance.main.master_user_secret[0].secret_arn
}
