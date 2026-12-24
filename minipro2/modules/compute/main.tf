# modules - 재사용 가능한 Terraform 모듈 폴더/compute - EC2/WAS 보안 그룹, Launch Template, Auto Scaling Group 구성/main.tf - 컴퓨트 및 ASG 리소스 정의
# 최신 Amazon Linux 2023 AMI 조회 (현재 provider 리전 기준)
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# EC2 Security Group (ALB SG -> 80 허용)
resource "aws_security_group" "myEC2_SG" {
  name        = "myEC2-SG"
  description = "Allow HTTP from ALB security group"
  vpc_id      = var.vpc_id

  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [var.alb_sg_id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = var.ec2_sg_tag
}

# Launch Template
resource "aws_launch_template" "myLT" {
  name_prefix   = "myLT-"
  image_id      = data.aws_ami.al2023.id
  instance_type = var.instance_type
  key_name      = var.key_name

  network_interfaces {
    associate_public_ip_address = false
    security_groups             = [aws_security_group.myEC2_SG.id]
  }

  user_data = filebase64(var.user_data_path)

  tag_specifications {
    resource_type = "instance"
    tags          = var.lt_tag
  }
}

# Auto Scaling Group
resource "aws_autoscaling_group" "myASG" {
  name                = "myASG"
  vpc_zone_identifier = var.private_subnet_ids
  target_group_arns   = [var.target_group_arn]
  health_check_type   = "ELB"
  health_check_grace_period = 120

  desired_capacity = var.desired_capacity
  min_size         = var.min_size
  max_size         = var.max_size

  launch_template {
    id      = aws_launch_template.myLT.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = var.asg_tag.Name
    propagate_at_launch = true
  }
}