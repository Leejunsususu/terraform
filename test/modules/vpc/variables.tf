# vpc
variable "myvpc_cidr" {
  default = "10.0.0.0/16"
}
variable "myvpc_tag" {
  default = {
    Name = "my_vpc"
  }
}

# subnet
variable "mysubnet_cidr" {
  default = "10.0.1.0/24"
}
variable "mysubnet_tag" {
  default = {
    Name = "my_subnet"
  }
}

# IGW
variable "myigw_tag" {
  default = {
    Name = "my_igw"
  }
}

# NAT Gateway
variable "mynat_tag" {
  default = {
    Name = "my_nat"
  }
}

# Routing Table
variable "myroutingtable_cidr" {
  default = "0.0.0.0/0"
}
variable "myroutingtable_tag" {
  default = {
    Name = "my_routingtable"
  }
}