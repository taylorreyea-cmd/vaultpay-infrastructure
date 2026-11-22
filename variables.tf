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

variable "multi_az" {
  description = "Enable Multi-AZ deployment for RDS"
  type        = bool
}

variable "backup_retention_period" {
  description = "Number of days to retain automated backups"
  type        = number
}

variable "deletion_protection" {
  description = "Prevent accidental deletion of the RDS instance"
  type        = bool
}

variable "skip_final_snapshot" {
  description = "Skip final snapshot when destroying the RDS instance"
  type        = bool
}
