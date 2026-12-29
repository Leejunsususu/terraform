# 루트 main.tf에서 전달받는 값

variable "github_repository" {
  description = "소스 저장소 (GitHub아이디/저장소이름)"
  type        = string
}

variable "github_branch" {
  description = "push를 감지할 브랜치"
  type        = string
}

variable "ecr_repository_url" {
  description = "이미지를 push할 ECR 주소"
  type        = string
}

variable "ecr_repository_arn" {
  description = "CodeBuild에 push 권한을 줄 ECR 저장소"
  type        = string
}

variable "container_name" {
  description = "새 이미지로 바꿀 컨테이너 이름 (태스크 정의와 같아야 함)"
  type        = string
}

variable "ecs_cluster_name" {
  description = "배포할 ECS 클러스터"
  type        = string
}

variable "ecs_service_name" {
  description = "배포할 ECS 서비스"
  type        = string
}

variable "ecs_execution_role_arn" {
  description = "CodePipeline이 ECS에 넘겨줄 태스크 실행 역할"
  type        = string
}
