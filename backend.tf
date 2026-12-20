terraform {
  backend "s3" {
    bucket       = "reye-vaultpay-terraform-state"
    key          = "vaultpay/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true

  }
}