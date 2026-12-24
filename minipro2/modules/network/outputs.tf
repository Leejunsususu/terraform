# modules - 재사용 가능한 Terraform 모듈 폴더/network - VPC, IGW, Public/Private 서브넷, 라우트 테이블, NAT 구성/outputs.tf - 네트워크 출력값
output "vpc_id" {
  value = aws_vpc.myVPC.id
}

output "public_subnet_ids" {
  value = [aws_subnet.myPubSN_a.id, aws_subnet.myPubSN_c.id]
}

output "private_subnet_ids" {
  value = [aws_subnet.myPriSN_a.id, aws_subnet.myPriSN_c.id]
}