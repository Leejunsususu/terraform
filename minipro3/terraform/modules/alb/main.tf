# =====================================================================
# alb 모듈 : 사용자 요청을 여러 컨테이너로 나눠 주는 로드 밸런서
#
#   사용자 → 리스너(80번 포트) → 대상 그룹 → 컨테이너 3개
# =====================================================================

# 로드 밸런서 본체
resource "aws_lb" "app" {
  name               = "myALB"
  load_balancer_type = "application" # HTTP를 처리하는 ALB
  security_groups    = [var.security_group_id]
  subnets            = var.subnet_ids
}

# 대상 그룹 : 요청을 전달받을 컨테이너 목록
# 컨테이너는 ECS 서비스가 자동으로 등록하고 해제한다.
resource "aws_lb_target_group" "app" {
  name        = "myALB-TG"
  port        = 80
  protocol    = "HTTP"
  target_type = "ip" # Fargate는 EC2 인스턴스가 없으므로 ip 방식을 쓴다.
  vpc_id      = var.vpc_id

  # 컨테이너를 뺄 때 처리 중인 요청을 기다리는 시간(초). 기본 300초를 줄여 배포를 빠르게 한다.
  deregistration_delay = 30

  # 상태 검사 : "/" 요청에 200으로 응답하는 컨테이너에만 요청을 보낸다.
  health_check {
    path    = "/"
    matcher = "200"
  }
}

# 리스너 : ALB의 80번 포트로 들어온 요청을 대상 그룹으로 보낸다.
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.app.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }
}
