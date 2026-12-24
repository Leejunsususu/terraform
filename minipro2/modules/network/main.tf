# modules - 재사용 가능한 Terraform 모듈 폴더/network - VPC, IGW, Public/Private 서브넷, 라우트 테이블, NAT 구성/main.tf - 네트워크 리소스 정의
resource "aws_vpc" "myVPC" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true
  instance_tenancy     = "default"
  tags                 = var.vpc_tag
}

# IGW
resource "aws_internet_gateway" "myIGW" {
  vpc_id = aws_vpc.myVPC.id
  tags   = var.igw_tag
}

# public subnet (2 AZ)
resource "aws_subnet" "myPubSN_a" {
  vpc_id                  = aws_vpc.myVPC.id
  cidr_block              = var.mypubsn_a_cidr
  availability_zone       = var.az_a
  map_public_ip_on_launch = true
  tags                    = var.mypubsn_a_tag
}

resource "aws_subnet" "myPubSN_c" {
  vpc_id                  = aws_vpc.myVPC.id
  cidr_block              = var.mypubsn_c_cidr
  availability_zone       = var.az_c
  map_public_ip_on_launch = true
  tags                    = var.mypubsn_c_tag
}

# private subnet (2 AZ)
resource "aws_subnet" "myPriSN_a" {
  vpc_id            = aws_vpc.myVPC.id
  cidr_block        = var.myprisn_a_cidr
  availability_zone = var.az_a
  tags              = var.myprisn_a_tag
}

resource "aws_subnet" "myPriSN_c" {
  vpc_id            = aws_vpc.myVPC.id
  cidr_block        = var.myprisn_c_cidr
  availability_zone = var.az_c
  tags              = var.myprisn_c_tag
}

# public routing table
resource "aws_route_table" "mypubRT" {
  vpc_id = aws_vpc.myVPC.id

  route {
    cidr_block = var.mypubrt_cidr
    gateway_id = aws_internet_gateway.myIGW.id
  }

  tags = var.mypubrt_tag
}

# public routing table associate
resource "aws_route_table_association" "myPubRTassoc_a" {
  subnet_id      = aws_subnet.myPubSN_a.id
  route_table_id = aws_route_table.mypubRT.id
}

resource "aws_route_table_association" "myPubRTassoc_c" {
  subnet_id      = aws_subnet.myPubSN_c.id
  route_table_id = aws_route_table.mypubRT.id
}

# NAT Gateway (private subnet outbound)
resource "aws_eip" "myNatEIP" {
  domain = "vpc"
  tags   = var.mynat_eip_tag
}

resource "aws_nat_gateway" "myNatGW" {
  allocation_id = aws_eip.myNatEIP.id
  subnet_id     = aws_subnet.myPubSN_a.id
  tags          = var.mynat_tag
  depends_on    = [aws_internet_gateway.myIGW]
}

# private routing table
resource "aws_route_table" "mypriRT" {
  vpc_id = aws_vpc.myVPC.id

  route {
    cidr_block     = var.mypubrt_cidr
    nat_gateway_id = aws_nat_gateway.myNatGW.id
  }

  tags = var.mypri_rt_tag
}

# private routing table associate
resource "aws_route_table_association" "myPriRTassoc_a" {
  subnet_id      = aws_subnet.myPriSN_a.id
  route_table_id = aws_route_table.mypriRT.id
}

resource "aws_route_table_association" "myPriRTassoc_c" {
  subnet_id      = aws_subnet.myPriSN_c.id
  route_table_id = aws_route_table.mypriRT.id
}