# outputs.tf - ALB DNS, VPC ID, DB 엔드포인트 등 출력값 정의

output "alb_dns_name" {
  value = module.alb.alb_dns_name
}

output "db_endpoint" {
  value = module.database.db_endpoint
}