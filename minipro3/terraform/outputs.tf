# =====================================================================
# outputs.tf : apply가 
# 나중에 다시 보려면 terraform output을 실행한다.
# =====================================================================

output "website_url" {
  description = "배포된 웹 페이지 주소"
  value       = "http://${module.alb.dns_name}"
}

output "ecr_repository_url" {
  description = "Docker 이미지가 저장되는 ECR 주소"
  value       = module.ecr.repository_url
}

output "connection_status" {
  description = "GitHub 연결 상태 (PENDING: 승인 필요, AVAILABLE: 승인 완료)"
  value       = module.cicd.connection_status
}
