# 루트 main.tf에서 전달받는 값

variable "vpc_id" {
  description = "대상 그룹을 만들 VPC ID"
  type        = string
}

variable "subnet_ids" {
  description = "ALB를 배치할 서브넷 (서로 다른 가용 영역 2개 이상 필요)"
  type        = list(string)
}

variable "security_group_id" {
  description = "ALB에 적용할 보안 그룹 ID"
  type        = string
}
