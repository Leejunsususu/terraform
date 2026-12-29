# =====================================================================
# ecs 모듈 : 컨테이너를 실행하는 환경
#
#   클러스터     : 서비스를 묶는 논리적 공간
#   태스크 정의  : 컨테이너 실행 설명서 (이미지, CPU, 메모리, 포트)
#   서비스       : 설명서대로 태스크를 정해진 수만큼 계속 유지
# =====================================================================

resource "aws_ecs_cluster" "main" {
  name = "mycluster"
}

# 컨테이너가 출력하는 로그를 모으는 곳. 7일이 지나면 자동 삭제된다.
resource "aws_cloudwatch_log_group" "ecs" {
  name              = "/ecs/mytask"
  retention_in_days = 7
}

# 태스크 정의
resource "aws_ecs_task_definition" "app" {
  family                   = "mytask"
  requires_compatibilities = ["FARGATE"] # 서버를 직접 관리하지 않는 방식
  network_mode             = "awsvpc"    # 태스크마다 IP를 하나씩 준다. Fargate는 필수
  cpu                      = 1024        # 1024 = 1 vCPU
  memory                   = 2048        # 2048 MB = 2 GB
  execution_role_arn       = aws_iam_role.execution.arn

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "X86_64"
  }

  # 컨테이너 설정은 JSON 형식이어야 해서 jsonencode로 변환한다.
  container_definitions = jsonencode([
    {
      name = var.container_name

      # 처음에는 ECR이 비어 있으므로 공개 httpd 이미지로 시작한다.
      # 파이프라인이 처음 성공하면 우리가 빌드한 ECR 이미지로 바뀐다.
      image     = "public.ecr.aws/docker/library/httpd:2.4"
      essential = true # 이 컨테이너가 멈추면 태스크 전체를 멈추고 새로 띄운다.

      portMappings = [{ containerPort = 80, hostPort = 80, protocol = "tcp" }]

      # 컨테이너 로그를 위에서 만든 CloudWatch 로그 그룹으로 보낸다.
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.ecs.name
          "awslogs-region"        = var.region
          "awslogs-stream-prefix" = "ecs"
        }
      }
    }
  ])
}

# 서비스 : 태스크가 죽으면 새로 띄워 desired_count를 유지한다.
resource "aws_ecs_service" "app" {
  name            = "myweb-svc"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.app.arn
  desired_count   = var.desired_count
  launch_type     = "FARGATE"

  # 컨테이너가 켜지는 동안(60초)은 ALB 상태 검사에 실패해도 종료하지 않는다.
  health_check_grace_period_seconds = 60

  network_configuration {
    subnets          = var.subnet_ids
    security_groups  = [var.security_group_id]
    assign_public_ip = true # 기본 VPC에는 NAT가 
  }

  # 실행된 컨테이너를 ALB 대상 그룹에 자동으로 등록한다.
  load_balancer {
    target_group_arn = var.target_group_arn
    container_name   = var.container_name
    container_port   = 80
  }

  # [중요] 태스크 정의가 바뀐 것은 Terraform이 무시한다.
  # 배포할 때마다 CodePipeline이 태스크 정의를 새 버전으로 바꾸는데,
  # 이 설정이 없으면 다음 terraform apply가 httpd 이미지로 되돌린다.
  lifecycle {
    ignore_changes = [task_definition]
  }

  # 실행 역할에 권한이 붙은 뒤에 서비스를 만든다.
  depends_on = [aws_iam_role_policy_attachment.execution]
}
