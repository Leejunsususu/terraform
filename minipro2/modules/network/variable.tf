# modules - 재사용 가능한 Terraform 모듈 폴더/network - VPC, IGW, Public/Private 서브넷, 라우트 테이블, NAT 구성/variables.tf - 네트워크 모듈 입력 변수
variable "az_a" {
  default = "us-east-2a"
}

variable "az_c" {
  default = "us-east-2b"
}

variable "vpc_cidr" {
  default = "10.0.0.0/16"
}

variable "vpc_tag" {
  default = {
    Name = "myVPC"
  }
}

variable "igw_tag" {
  default = {
    Name = "myIGW"
  }
}

variable "mypubsn_a_cidr" {
  default = "10.0.1.0/24"
}

variable "mypubsn_c_cidr" {
  default = "10.0.2.0/24"
}

variable "mypubsn_a_tag" {
  default = {
    Name = "myPubSN-a"
  }
}

variable "mypubsn_c_tag" {
  default = {
    Name = "myPubSN-c"
  }
}

variable "myprisn_a_cidr" {
  default = "10.0.11.0/24"
}

variable "myprisn_c_cidr" {
  default = "10.0.12.0/24"
}

variable "myprisn_a_tag" {
  default = {
    Name = "myPriSN-a"
  }
}

variable "myprisn_c_tag" {
  default = {
    Name = "myPriSN-c"
  }
}

variable "mypubrt_cidr" {
  default = "0.0.0.0/0"
}

variable "mypubrt_tag" {
  default = {
    Name = "myPubRT"
  }
}

variable "mynat_eip_tag" {
  default = {
    Name = "myNatEIP"
  }
}

variable "mynat_tag" {
  default = {
    Name = "myNatGW"
  }
}

variable "mypri_rt_tag" {
  default = {
    Name = "myPriRT"
  }
}