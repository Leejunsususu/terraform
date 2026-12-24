# modules - 재사용 가능한 Terraform 모듈 폴더/database - DB 보안 그룹, 서브넷 그룹, RDS/Aurora 클러스터 구성/outputs.tf - DB 엔드포인트 등 출력값
output "db_endpoint" {
  value = aws_db_instance.myRDS.address
}

output "db_port" {
  value = aws_db_instance.myRDS.port
}

output "db_sg_id" {
  value = aws_security_group.myDB_SG.id
}