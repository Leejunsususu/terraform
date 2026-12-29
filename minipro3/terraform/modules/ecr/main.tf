# =====================================================================
# ecr 모듈 : Docker 이미지 저장소
# CodeBuild가 (push), ECS가 (pull).
# =====================================================================

resource "aws_ecr_repository" "app" {
  name = "cicd/myecr"

  # 이미지가 남아 있어도 terraform destroy로 지울 수 있게 한다. (실습용)
  force_delete = true
}
