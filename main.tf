provider "aws" {
  region = "us-east-1"
}

module "vpc" {
  source = "./modules/vpc"

  project_name             = var.project_name
  vpc_cidr                 = var.vpc_cidr
  public_subnet_cidrs      = var.public_subnet_cidrs
  app_private_subnet_cidrs = var.app_private_subnet_cidrs
  db_private_subnet_cidrs  = var.db_private_subnet_cidrs
}

module "database" {
  source = "./modules/database"

  project_name            = var.project_name
  vpc_id                  = module.vpc.vpc_id
  db_private_subnet_ids   = module.vpc.db_private_subnet_ids
  app_security_group_id   = aws_security_group.app_sg.id
  db_name                 = var.db_name
  db_username             = var.db_username
  multi_az                = var.multi_az
  backup_retention_period = var.backup_retention_period
  deletion_protection     = var.deletion_protection
  skip_final_snapshot     = var.skip_final_snapshot
}

module "application" {
  source = "./modules/application"

  project_name           = var.project_name
  vpc_id                 = module.vpc.vpc_id
  public_subnet_ids      = module.vpc.public_subnet_ids
  app_private_subnet_ids = module.vpc.app_private_subnet_ids
  app_security_group_id  = aws_security_group.app_sg.id
  db_endpoint            = module.database.db_endpoint
  db_port                = module.database.db_port
  db_name                = module.database.db_name
  db_master_secret_arn   = module.database.db_master_secret_arn
  image_tag              = var.image_tag
  ecr_force_delete       = var.ecr_force_delete
  s3_force_destroy       = var.s3_force_destroy
}