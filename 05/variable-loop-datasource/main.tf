# Provider 설정
provider "aws" {
    region = var.aws_region
}

# VPC 생성
resource "aws_vpc" "main" {
    cidr_block = var.vpc_cidr
    instance_tenancy = "default"
    tags = {
        Name = "Main"
        Admin = "ljs"
        Location = "Seoul"
    }
}

# Subnet 생성
resource "aws_subnet" "subnets" {
    count = "${length(data.aws_availability_zones.azs.names)}"
    vpc_id = "${aws_vpc.main.id}"
    cidr_block = "${element(var.subnet_cidr, count.index)}"

    tags = {
        Name = "Subnet-${count.index+1}"  
        Admin = "ljs"
        Location = "Seoul"
    }
}
