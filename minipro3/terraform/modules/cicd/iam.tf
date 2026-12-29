# =====================================================================
# iam.tf : CodeBuild와 CodePipeline이 사용할 역할과 권한
# 콘솔에서는 자동으로 만들어지지만 Terraform에서는 직접 적어야 한다.
# 필요한 작업과 대상만 허용한다. (최소 권한 원칙)
# =====================================================================

# 신뢰 정책 : 각 서비스가 자기 역할만 쓸 수 있게 한다.
# for_each로 같은 모양의 정책을 서비스별로 하나씩, 총 2개 만든다.
data "aws_iam_policy_document" "assume" {
  for_each = toset(["codebuild", "codepipeline"])

  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["${each.key}.amazonaws.com"]
    }
  }
}

# ---------------------------------------------------------------------
# 1. CodeBuild 역할
# ---------------------------------------------------------------------
resource "aws_iam_role" "codebuild" {
  name               = "codebuild-mybuild-service-role"
  assume_role_policy = data.aws_iam_policy_document.assume["codebuild"].json
}

data "aws_iam_policy_document" "codebuild" {
  # 빌드 로그 쓰기
  statement {
    sid       = "Logs"
    actions   = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["${aws_cloudwatch_log_group.codebuild.arn}:*"]
  }

  # 소스 코드를 S3에서 받고, 빌드 결과를 S3에 저장
  statement {
    sid       = "Artifacts"
    actions   = ["s3:GetObject", "s3:GetObjectVersion", "s3:PutObject"]
    resources = ["${aws_s3_bucket.artifacts.arn}/*"]
  }

  # ECR 로그인 (docker login)
  statement {
    sid       = "EcrLogin"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"] # 이 권한은 특정 저장소를 지정할 수 없다.
  }

  # 우리 ECR 저장소에 이미지 올리기 (docker push)
  statement {
    sid = "EcrPush"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart",
      "ecr:CompleteLayerUpload",
      "ecr:PutImage",
      "ecr:BatchGetImage",
      "ecr:GetDownloadUrlForLayer",
    ]
    resources = [var.ecr_repository_arn]
  }
}

# 위에서 작성한 권한을 역할에 붙인다.
resource "aws_iam_role_policy" "codebuild" {
  name   = "mycodebuild-policy"
  role   = aws_iam_role.codebuild.id
  policy = data.aws_iam_policy_document.codebuild.json
}

# ---------------------------------------------------------------------
# 2. CodePipeline 역할
# ---------------------------------------------------------------------
resource "aws_iam_role" "codepipeline" {
  name               = "myPipeline-service-role"
  assume_role_policy = data.aws_iam_policy_document.assume["codepipeline"].json
}

data "aws_iam_policy_document" "codepipeline" {
  # 아티팩트 버킷 정보 조회
  statement {
    sid       = "ArtifactBucket"
    actions   = ["s3:GetBucketVersioning", "s3:GetBucketLocation", "s3:ListBucket"]
    resources = [aws_s3_bucket.artifacts.arn]
  }

  # 아티팩트 파일 읽기, 쓰기
  statement {
    sid       = "ArtifactObjects"
    actions   = ["s3:GetObject", "s3:GetObjectVersion", "s3:PutObject"]
    resources = ["${aws_s3_bucket.artifacts.arn}/*"]
  }

  # [Source 단계] GitHub 연결 사용
  # 이전 실습에서 "Unable to use Connection" 오류가 났던 권한이다.
  statement {
    sid = "GitHubConnection"
    actions = [
      "codeconnections:UseConnection",
      "codestar-connections:UseConnection", # 예전 이름
    ]
    resources = [aws_codeconnections_connection.github.arn]
  }

  # [Build 단계] 빌드 시작, 결과 확인
  statement {
    sid       = "StartBuild"
    actions   = ["codebuild:StartBuild", "codebuild:BatchGetBuilds"]
    resources = [aws_codebuild_project.app.arn]
  }

  # [Deploy 단계] 새 태스크 정의 등록, 서비스 업데이트, 배포 상태 확인
  statement {
    sid = "DeployToEcs"
    actions = [
      "ecs:DescribeServices",
      "ecs:DescribeTaskDefinition",
      "ecs:DescribeTasks",
      "ecs:ListTasks",
      "ecs:RegisterTaskDefinition",
      "ecs:TagResource",
      "ecs:UpdateService",
    ]
    resources = ["*"]
  }

  # [Deploy 단계] 새 태스크 정의에 실행 역할을 넘겨주는 권한
  # 아무 역할이나 넘기지 못하게 대상 역할과 받는 서비스를 제한한다.
  statement {
    sid       = "PassExecutionRole"
    actions   = ["iam:PassRole"]
    resources = [var.ecs_execution_role_arn]

    condition {
      test     = "StringEqualsIfExists"
      variable = "iam:PassedToService"
      values   = ["ecs.amazonaws.com", "ecs-tasks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role_policy" "codepipeline" {
  name   = "mypipeline-policy"
  role   = aws_iam_role.codepipeline.id
  policy = data.aws_iam_policy_document.codepipeline.json
}
