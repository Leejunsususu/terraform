# main.tf - 모듈 호출 및 리소스 연결
provider "aws" {
   region = var.aws_region
}

module "network" {
  source = "./modules/network"
}

module "alb" {
  source = "./modules/alb"

  vpc_id            = module.network.vpc_id
  public_subnet_ids = module.network.public_subnet_ids
}

module "compute" {
  source = "./modules/compute"

  vpc_id             = module.network.vpc_id
  private_subnet_ids = module.network.private_subnet_ids
  alb_sg_id          = module.alb.alb_sg_id
  target_group_arn   = module.alb.target_group_arn
  key_name           = "my-keypair"
  user_data_path     = "${path.root}/scripts/user_data.sh"
}

module "database" {
  source = "./modules/database"

  vpc_id             = module.network.vpc_id
  private_subnet_ids = module.network.private_subnet_ids
  ec2_sg_id          = module.compute.ec2_sg_id
  db_password        = var.db_password
}