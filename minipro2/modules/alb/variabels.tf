variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "public_subnet_ids" {
  type        = list(string)
  description = "Public 서브넷 ID 2개"
}

variable "alb_sg_tag" {
  default = {
    Name = "myALB-SG"
  }
}

variable "alb_tag" {
  default = {
    Name = "myALB"
  }
}

variable "tg_tag" {
  default = {
    Name = "myTG"
  }
}