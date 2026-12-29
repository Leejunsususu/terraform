# cicd 모듈이 배포할 위치를 알 수 있게 내보내는 값

output "cluster_name" {
  description = "ECS 클러스터 이름"
  value       = aws_ecs_cluster.main.name
}

output "service_name" {
  description = "ECS 서비스 이름"
  value       = aws_ecs_service.app.name
}

output "execution_role_arn" {
  description = "태스크 실행 역할. CodePipeline이 새 태스크 정의를 등록할 때 필요하다."
  value       = aws_iam_role.execution.arn
}
