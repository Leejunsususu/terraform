# 루트 main.tf에서 전달받는 값

variable "region" {
  description = "컨테이너 로그를 보낼 리전"
  type        = string
}

variable "container_name" {
  description = "컨테이너 이름"
  type        = string
}

variable "desired_count" {
  description = "실행할 태스크 수"
  type        = number
}

variable "subnet_ids" {
  description = "컨테이너를 배치할 서브넷"
  type        = list(string)
}

variable "security_group_id" {
  description = "컨테이너에 적용할 보안 그룹 ID"
  type        = string
}

variable "target_group_arn" {
  description = "컨테이너를 등록할 ALB 대상 그룹"
  type        = string
}
