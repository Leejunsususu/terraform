# =====================================================================
# variables.tf : 실행할 때 바꿀 수 있는 입력값
# 값은 terraform.tfvars에 적는다. default가 있으면 적지 않아도 된다.
# =====================================================================

variable "region" {
  description = "리소스를 만들 AWS 리전 (기본값: 서울)"
  type        = string
  default     = "ap-northeast-2"
}

# default가 terraform.tfvars에 반드시 적어야 한다.
variable "github_repository" {
  description = "소스 저장소 (형식: GitHub아이디/저장소이름)"
  type        = string

  # 형식이 틀리면 AWS에 요청하기 전에 오류로 알려 준다.
  validation {
    condition     = can(regex("^[A-Za-z0-9-]+/[A-Za-z0-9._-]+$", var.github_repository))
    error_message = "GitHub아이디/저장소이름 형식으로 입력하세요. 예: myid/myrepo"
  }
}

variable "github_branch" {
  description = "push를 감지할 브랜치"
  type        = string
  default     = "main"
}

variable "container_name" {
  description = "컨테이너 이름. 태스크 정의, 로드 밸런서, imagedefinitions.json이 모두 이 값을 쓴다."
  type        = string
  default     = "myweb"
}

variable "desired_count" {
  description = "항상 실행해 둘 태스크(컨테이너) 수"
  type        = number
  default     = 3
}
