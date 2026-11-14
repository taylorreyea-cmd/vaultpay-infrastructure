resource "aws_vpc" "reye-vaultpay-vpc" {
  cidr_block       = "10.0.0.0/20"
  instance_tenancy = "default"
  enable_dns_support = true
  enable_dns_hostnames = true

  tags = {
    Name = "vaultpay-vpc"
    Project = "VaultPay"
  }
}

