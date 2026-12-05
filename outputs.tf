output "ecr_repository_url" {
  description = "URL of the ECR repository holding the VaultPay container image"
  value       = aws_ecr_repository.main.repository_url
}

output "runtime_bucket_name" {
  description = "Name of the S3 bucket holding VaultPay runtime data"
  value       = aws_s3_bucket.main.id
}