variable "vpc_cidr" {
  description = "CIDR block for the VaultPay VPC"
  type        = string
}

variable "public_subnet_cidrs" {
  description = "List of CIDR blocks for the public subnets"
  type        = list(string)
  
}
