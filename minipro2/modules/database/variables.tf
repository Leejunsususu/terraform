# modules - 재사용 가능한 Terraform 모듈 폴더/database - DB 보안 그룹, 서브넷 그룹, RDS/Aurora 클러스터 구성/variables.tf - DB 모듈 입력 변수
variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "private_subnet_ids" {
  type        = list(string)
  description = "Private 서브넷 ID 2개"
}

variable "ec2_sg_id" {
  type        = string
  description = "EC2(ASG) 보안 그룹 ID"
}

variable "db_name" {
  type    = string
  default = "appdb"
}

variable "db_username" {
  type    = string
  default = "admin"
}

variable "db_password" {
  type        = string
  sensitive   = true
  description = "RDS 마스터 비밀번호 (8자 이상, 특수문자 제한 준수)"
}

variable "db_instance_class" {
  type    = string
  default = "db.t3.micro"
}

variable "allocated_storage" {
  type    = number
  default = 20
}

variable "db_sg_tag" {
  default = {
    Name = "myDB-SG"
  }
}

variable "db_subnet_group_tag" {
  default = {
    Name = "myDB-SubnetGroup"
  }
}

variable "db_tag" {
  default = {
    Name = "myRDS"
  }
}