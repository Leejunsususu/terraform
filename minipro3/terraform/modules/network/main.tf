# =====================================================================
# network 모듈 : 기본 VPC를 조회하고 보안 그룹 2개를 만든다.
#
#   인터넷 ──80──→ [ALB 보안 그룹] ──80──→ [ECS 보안 그룹] 컨테이너
# =====================================================================

# data : 새로 만들지 않고, 이미 있는 것을 조회만 한다.
# 계정에 기본으로 있는 VPC를 찾는다.
data "aws_vpc" "default" {
  default = true
}

# 위 VPC 안에서 가용 영역마다 있는 기본 서브넷을 모두 찾는다.
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }

  filter {
    name   = "default-for-az"
    values = ["true"]
  }
}

# resource : 실제로 새로 만드는 것
# ALB용 보안 그룹 : 누구나 80번 포트로 접속할 수 있다.
resource "aws_security_group" "alb" {
  name        = "myALB-sg"
  description = "Allow HTTP from internet" # 이 항목에는 한글을 쓸 수 없다.
  vpc_id      = data.aws_vpc.default.id

  # ingress : 들어오는 트래픽 규칙
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # 모든 IP
  }

  # egress : 나가는 트래픽 규칙
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1" # 모든 프로토콜
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# ECS 컨테이너용 보안 그룹 : ALB를 거친 요청만 받는다.
# 컨테이너에 공인 IP가 
resource "aws_security_group" "ecs" {
  name        = "myweb-sg"
  description = "Allow HTTP from ALB only"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id] # IP 대신 ALB 보안 그룹을 허용
  }

  # 이미지 다운로드와 로그 전송을 위해 밖으로 나가는 통신은 허용한다.
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
