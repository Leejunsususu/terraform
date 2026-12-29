# =====================================================================
# 태스크 실행 역할 : ECS
#
# IAM 역할은 두 부분으로 나뉜다.
#   1) 신뢰 정책 : 누가 이 역할을 쓸 수 있는가
#   2) 권한 정책 : 이 역할로 무엇을 할 수 있는가
# =====================================================================

# 1) 신뢰 정책 : ECS 태스크만 이 역할을 쓸 수 있다.
data "aws_iam_policy_document" "assume" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "execution" {
  name               = "myecsTaskExecutionRole"
  assume_role_policy = data.aws_iam_policy_document.assume.json
}

# 2) 권한 정책 : AWS가. (ECR pull, 로그 쓰기)
resource "aws_iam_role_policy_attachment" "execution" {
  role       = aws_iam_role.execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}
