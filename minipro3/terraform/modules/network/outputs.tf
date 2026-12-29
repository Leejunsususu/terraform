# 다른 모듈이 사용할 수 있게 내보내는 값
# 모듈 안의 리소스는 밖에서 직접 볼 수 없어서 output으로 꺼내야 한다.

output "vpc_id" {
  description = "기본 VPC ID"
  value       = data.aws_vpc.default.id
}

output "subnet_ids" {
  description = "기본 서브넷 ID 목록"
  value       = data.aws_subnets.default.ids
}

output "alb_security_group_id" {
  description = "ALB용 보안 그룹 ID"
  value       = aws_security_group.alb.id
}

output "ecs_security_group_id" {
  description = "ECS 컨테이너용 보안 그룹 ID"
  value       = aws_security_group.ecs.id
}
