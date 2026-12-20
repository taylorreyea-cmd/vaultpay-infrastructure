variable "app_security_group_id" {
  description = "ID of the application security group attached to the EC2 instances"
  type        = string
}

variable "db_master_secret_arn" {
  description = "ARN of the Secrets Manager secret holding the database master password"
  type        = string
}

variable "db_endpoint" {
  description = "Hostname of the RDS database"
  type        = string
}

variable "db_port" {
  description = "Port of the RDS database"
  type        = number
}

variable "db_name" {
  description = "Name of the database the app connects to"
  type        = string
}

variable "app_private_subnet_ids" {
  description = "IDs of the app-private subnets used by the Auto Scaling Group"
  type        = list(string)
}

variable "project_name" {
  description = "Project name used for resource naming and tags"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC where the application tier is created"
  type        = string
}

variable "public_subnet_ids" {
  description = "IDs of the public subnets used by the load balancer"
  type        = list(string)
}

variable "image_tag" {
  description = "Container image tag to deploy."
  type        = string
  default     = "latest"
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