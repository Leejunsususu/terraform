# modules - 재사용 가능한 Terraform 모듈 폴더/alb - 보안 그룹, ALB, Target Group, Listener 구성/outputs.tf - ALB DNS 및 TG ARN 등 출력값
output "alb_sg_id" {
  value = aws_security_group.myALB_SG.id
}

output "target_group_arn" {
  value = aws_lb_target_group.myTG.arn
}

output "alb_dns_name" {
  value = aws_lb.myALB.dns_name
}