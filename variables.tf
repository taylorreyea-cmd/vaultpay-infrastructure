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

