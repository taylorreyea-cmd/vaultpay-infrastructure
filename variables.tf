variable "project_name" {
  description = "Project name used for resource naming and tags"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VaultPay VPC"
  type        = string
}

variable "public_subnet_cidrs" {
  description = "List of CIDR blocks for the public subnets"
  type        = list(string)
}

variable "app_private_subnet_cidrs" {
  description = "List of CIDR blocks for the app-private subnets"
  type        = list(string)
}

variable "db_private_subnet_cidrs" {
  description = "List of CIDR blocks for the db-private subnets"
  type        = list(string)
}

variable "db_name" {
  description = "The name of the database to create in the RDS instance."
  type        = string
}

variable "db_username" {
  description = "The master username for the RDS database."
  type        = string
}

variable "multi_az" {
  description = "Whether to deploy the RDS instance across multiple availability zones."
  type        = bool
}

variable "backup_retention_period" {
  description = "Number of days to retain automated backups."
  type        = number
}

variable "deletion_protection" {
  description = "Whether deletion protection is enabled on the RDS instance."
  type        = bool
}

variable "skip_final_snapshot" {
  description = "Whether to skip the final snapshot when the instance is destroyed."
  type        = bool
}
variable "ecr_force_delete" {
  description = "Allow terraform destroy to delete the ECR repository even if it contains images"
  type        = bool
  default     = false
}

variable "s3_force_destroy" {
  description = "Allow terraform destroy to delete the S3 bucket even if it contains objects"
  type        = bool
  default     = false
}

variable "image_tag" {
  description = "Container image tag to deploy."
  type        = string
  default     = "latest"
}

