# modules - 재사용 가능한 Terraform 모듈 폴더/database - DB 보안 그룹, 서브넷 그룹, RDS/Aurora 클러스터 구성/main.tf - DB 클러스터 리소스 정의
# DB Security Group (EC2 SG -> 3306 허용)
resource "aws_security_group" "myDB_SG" {
  name        = "myDB-SG"
  description = "Allow MySQL inbound traffic from EC2 security group"
  vpc_id      = var.vpc_id

  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [var.ec2_sg_id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = var.db_sg_tag
}

# DB Subnet Group
resource "aws_db_subnet_group" "myDB_SubnetGroup" {
  name       = "mydb-subnet-group"
  subnet_ids = var.private_subnet_ids

  tags = var.db_subnet_group_tag
}

# RDS Instance (MySQL)
resource "aws_db_instance" "myRDS" {
  identifier             = "mydb-instance"
  engine                 = "mysql"
  engine_version         = "8.0"
  instance_class         = var.db_instance_class
  allocated_storage      = var.allocated_storage
  db_name                = var.db_name
  username               = var.db_username
  password               = var.db_password
  db_subnet_group_name   = aws_db_subnet_group.myDB_SubnetGroup.name
  vpc_security_group_ids = [aws_security_group.myDB_SG.id]

  publicly_accessible = false
  multi_az            = false
  skip_final_snapshot = true
  deletion_protection = false

  tags = var.db_tag
}