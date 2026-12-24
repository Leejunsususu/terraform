provider "aws" {
  region = "us-east-2"
}

module "mynet" {
  source = "../modules/net"

#   vpc_cidr = "172.16.0.0/16"
#   pubsn_cidr = "172.16.1.0/24"
}

module "myec2" {
  source = "../modules/ec2"

#   vpc_id = module.mynet.vpc_id
#   subnet_id = module.mynet.subnet_id
}