# =====================================================================
# main.tf (루트 모듈) : 5개 모듈을 불러와 서로 연결한다.
#
#   network ─→ alb ─→ ecs ─→ cicd
#                     ecr ──↗
#
# - source      : 모듈 코드가 있는 폴더
# - 왼쪽 이름    : 모듈의 variables.tf에 선언된 입력값
# - module.A.B  : A 모듈의 outputs.tf가 내보낸 B 값
#
# 만드는 순서를 직접 적지 않아도, 어떤 모듈의 출력값을 쓰는지 보고
# Terraform이 순서를 알아서 정한다.
# =====================================================================

# 1. 네트워크 : 기본 VPC 조회, 보안 그룹 생성
module "network" {
  source = "./modules/network"
}

# 2. 로드 밸런서 : 사용자의 HTTP 요청을 받아 컨테이너로 나눠 준다.
module "alb" {
  source = "./modules/alb"

  vpc_id            = module.network.vpc_id
  subnet_ids        = module.network.subnet_ids
  security_group_id = module.network.alb_security_group_id
}

# 3. 이미지 저장소 : CodeBuild가 Docker 이미지를 보관한다.
module "ecr" {
  source = "./modules/ecr"
}

# 4. 컨테이너 실행 환경 : Fargate로 웹 컨테이너를 실행한다.
module "ecs" {
  source = "./modules/ecs"

  region            = var.region
  container_name    = var.container_name
  desired_count     = var.desired_count
  subnet_ids        = module.network.subnet_ids
  security_group_id = module.network.ecs_security_group_id
  target_group_arn  = module.alb.target_group_arn
}

# 5. CI/CD : GitHub 연결, CodeBuild, CodePipeline
module "cicd" {
  source = "./modules/cicd"

  # 소스(GitHub)
  github_repository = var.github_repository
  github_branch     = var.github_branch

  # 빌드 결과를 올릴 곳(ECR)
  ecr_repository_url = module.ecr.repository_url
  ecr_repository_arn = module.ecr.repository_arn

  # 배포할 곳(ECS)
  container_name         = var.container_name
  ecs_cluster_name       = module.ecs.cluster_name
  ecs_service_name       = module.ecs.service_name
  ecs_execution_role_arn = module.ecs.execution_role_arn
}
