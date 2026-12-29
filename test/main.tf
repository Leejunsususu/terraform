# aws
provider "aws" {
  region = "us-east-2"
}

# ec2
module "ec2" {
  source = "./modules/ec2"
  vpc_id = module.vpc.vpc_id
  subnet_id = module.vpc.subnet_id
  key_name = "terraform-ec2-key"
}

# vpc
module "vpc" {
  source = "./modules/vpc"
}


