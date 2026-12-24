# modules - 재사용 가능한 Terraform 모듈 폴더/compute - EC2/WAS 보안 그룹, Launch Template, Auto Scaling Group 구성/outputs.tf - ASG 이름 등 출력값
output "ec2_sg_id" {
  value = aws_security_group.myEC2_SG.id
}

output "asg_name" {
  value = aws_autoscaling_group.myASG.name
}