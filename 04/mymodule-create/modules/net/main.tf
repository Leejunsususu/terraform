# VPC
resource "aws_vpc" "myVPC" {
  cidr_block       = var.vpc_cidr
  instance_tenancy = "default"
  enable_dns_hostnames = true
  tags = var.vpc_tag
}

# IGW
resource "aws_internet_gateway" "myIGW" {
  vpc_id = aws_vpc.myVPC.id
  tags = var.vpc_igw_tag
}

# Subnet
resource "aws_subnet" "myPubSN" {
  vpc_id     = aws_vpc.myVPC.id
  cidr_block = var.vpc_cidr_pubSN
  map_public_ip_on_launch = true
  tags = var.vpc_pubSN_tag
}

# Routing Table
resource "aws_route_table" "mypubRT" {
  vpc_id = aws_vpc.myVPC.id

  route {
    cidr_block = var.vpc_cidr_RT
    gateway_id = aws_internet_gateway.myIGW.id
  }

  tags = var.vpc_rt-tag
}

resource "aws_route_table_association" "mypubRTassoc" {
  subnet_id      = aws_subnet.myPubSN.id
  route_table_id = aws_route_table.mypubRT.id
}


