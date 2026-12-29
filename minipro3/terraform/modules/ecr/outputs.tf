output "repository_url" {
  description = "이미지를 push/pull 할 주소"
  value       = aws_ecr_repository.app.repository_url
}

output "repository_arn" {
  description = "IAM 정책에서 이 저장소를 지정할 때 쓰는 고유 이름"
  value       = aws_ecr_repository.app.arn
}
