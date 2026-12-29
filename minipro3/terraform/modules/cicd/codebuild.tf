# =====================================================================
# codebuild.tf : Docker 이미지를 빌드해서 ECR에 올린다.
# 실제 빌드 명령은 myrepo 저장소의 buildspec.yml에 적혀 있다.
# =====================================================================

# 빌드 로그를 모으는 곳. 빌드가 실패하면 여기서 원인을 찾는다.
resource "aws_cloudwatch_log_group" "codebuild" {
  name              = "/aws/codebuild/mybuild"
  retention_in_days = 7
}

resource "aws_codebuild_project" "app" {
  name         = "mybuild"
  service_role = aws_iam_role.codebuild.arn

  # 소스 코드는 GitHub에서 직접 받지 않고 CodePipeline에서 넘겨받는다.
  source {
    type      = "CODEPIPELINE"
    buildspec = "minipro3/app/buildspec.yml"
  }

  # 빌드 결과(imagedefinitions.json)도 CodePipeline에 넘겨준다.
  artifacts {
    type = "CODEPIPELINE"
  }

  # 빌드할 때 잠깐 사용하는 서버 환경
  environment {
    type            = "LINUX_CONTAINER"
    compute_type    = "BUILD_GENERAL1_SMALL"                          # 
    image           = "aws/codebuild/amazonlinux-x86_64-standard:5.0" # Amazon Linux 2023
    privileged_mode = true                                            # 빌드 환경 안에서 docker build를 하려면 필요하다.

    # buildspec.yml에서 $REPOSITORY_URI, $CONTAINER_NAME으로 쓰는 값
    # 계정 번호가 들어간 주소를 GitHub에 적지 않아도 된다.
    environment_variable {
      name  = "REPOSITORY_URI"
      value = var.ecr_repository_url
    }

    environment_variable {
      name  = "CONTAINER_NAME"
      value = var.container_name
    }
  }

  logs_config {
    cloudwatch_logs {
      group_name = aws_cloudwatch_log_group.codebuild.name
    }
  }

  # 역할에 권한이 붙은 뒤에 프로젝트를 만든다.
  depends_on = [aws_iam_role_policy.codebuild]
}
