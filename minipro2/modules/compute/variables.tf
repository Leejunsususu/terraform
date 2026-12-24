# modules - 재사용 가능한 Terraform 모듈 폴더/compute - EC2/WAS 보안 그룹, Launch Template, Auto Scaling Group 구성/variables.tf - 컴퓨트 모듈 입력 변수
variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "private_subnet_ids" {
  type        = list(string)
  description = "Private 서브넷 ID 2개"
}

variable "alb_sg_id" {
  type        = string
  description = "ALB 보안 그룹 ID"
}

variable "target_group_arn" {
  type        = string
  description = "ALB Target Group ARN"
}

variable "instance_type" {
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  type        = string
  description = "us-east-2에 존재하는 EC2 키 페어 이름"
}

variable "user_data_path" {
  type        = string
  description = "user_data.sh 파일 경로"
}

variable "desired_capacity" {
  type    = number
  default = 2
}

variable "min_size" {
  type    = number
  default = 1
}

variable "max_size" {
  type    = number
  default = 4
}

variable "ec2_sg_tag" {
  default = {
    Name = "myEC2-SG"
  }
}

variable "lt_tag" {
  default = {
    Name = "myLT"
  }
}

variable "asg_tag" {
  default = {
    Name = "myASG"
  }
}