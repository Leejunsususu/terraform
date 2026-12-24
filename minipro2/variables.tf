# variables.tf - CIDR, AZ, 키페어, DB 계정 등 입력 변수 정의
variable "aws_region" {
   default = "us-east-2"
}

variable "db_password" {
  type      = string
  sensitive = true
}