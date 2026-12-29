output "dns_name" {
  description = "ALB 접속 주소"
  value       = aws_lb.app.dns_name
}

output "target_group_arn" {
  description = "ECS 서비스가 컨테이너를 등록할 대상 그룹"
  value       = aws_lb_target_group.app.arn

  # ECS 서비스는 대상 그룹이 ALB에 연결된 뒤에 만들어야 오류가 없다.
  # 그래서 리스너가 만들어진 다음에 이 값을 내보낸다.
  depends_on = [aws_lb_listener.http]
}
