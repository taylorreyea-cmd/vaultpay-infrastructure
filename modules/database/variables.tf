variable "project_name" {
  description = "Project name used for resource naming and tags"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC where database resources will be created"
  type        = string
}

variable "db_private_subnet_ids" {
  description = "List of database-private subnet IDs for the DB subnet group"
  type        = list(string)
}

variable "app_private_subnet_cidrs" {
  description = "List of application-tier CIDR blocks allowed to connect to PostgreSQL"
  type        = list(string)
}

variable "db_name" {
  description = "Name of the initial PostgreSQL database"
  type        = string
}

variable "db_username" {
  description = "Master username for the PostgreSQL database"
  type        = string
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
