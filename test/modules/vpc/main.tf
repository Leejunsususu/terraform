# vpc
resource "aws_vpc" "my_vpc" {
  cidr_block       = var.myvpc_cidr
  instance_tenancy = "default"

  tags = var.myvpc_tag
}

# subnet
resource "aws_subnet" "my_subnet" {
  vpc_id     = aws_vpc.my_vpc.id
  cidr_block = var.mysubnet_cidr

  tags = var.mysubnet_tag
}

# IGW
resource "aws_internet_gateway" "my_igw" {
  vpc_id = aws_vpc.my_vpc.id

  tags = var.myigw_tag
}

# NAT Gateway
resource "aws_eip" "my_eip" {
  domain   = "vpc"
}

resource "aws_nat_gateway" "my_nat" {
  allocation_id = aws_eip.my_eip.id
  subnet_id     = aws_subnet.my_subnet.id

  tags = var.mynat_tag

  depends_on = [aws_internet_gateway.my_igw]
}

# Routing Table
resource "aws_route_table" "my_routingtable" {
  vpc_id = aws_vpc.my_vpc.id

  route {
    cidr_block = var.myroutingtable_cidr
    gateway_id = aws_internet_gateway.my_igw.id
  }

  tags = var.myroutingtable_tag
}

resource "aws_route_table_association" "my_routingassoc" {
  subnet_id      = aws_subnet.my_subnet.id
  route_table_id = aws_route_table.my_routingtable.id
}

