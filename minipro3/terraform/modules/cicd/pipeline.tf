# =====================================================================
# pipeline.tf : 전체 과정을 순서대로 실행하는 CodePipeline
#
#   Source(GitHub) → Build(CodeBuild) → Deploy(ECS)
#
# 단계끼리는 S3 버킷에 파일(아티팩트)을 넣고 꺼내며 결과를 주고받는다.
#   SourceArtifact : GitHub에서 받은 소스 코드
#   BuildArtifact  : imagedefinitions.json (배포할 이미지 주소)
# =====================================================================

# 아티팩트를 보관하는 S3 버킷
resource "aws_s3_bucket" "artifacts" {
  # 버킷 이름은 전 세계에서 겹치면 안 되므로 뒤에 임의의 문자를 자동으로 붙인다.
  bucket_prefix = "miniproject3-pipeline-"

  # 파일이 남아 있어도 terraform destroy로 지울 수 있게 한다. (실습용)
  force_destroy = true
}

# 버킷이 외부에 공개되지 않도록 모두 막는다.
resource "aws_s3_bucket_public_access_block" "artifacts" {
  bucket                  = aws_s3_bucket.artifacts.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_codepipeline" "app" {
  name           = "myPipeline"
  role_arn       = aws_iam_role.codepipeline.arn
  pipeline_type  = "V2"
  execution_mode = "QUEUED" # 연속으로 push하면 앞의 실행이 끝난 뒤 차례로 처리한다.

  artifact_store {
    type     = "S3"
    location = aws_s3_bucket.artifacts.bucket
  }

  # ---------- 1단계 Source : GitHub에서 코드를 가져온다 ----------
  stage {
    name = "Source"

    action {
      name             = "Source"
      category         = "Source"
      owner            = "AWS"
      provider         = "CodeStarSourceConnection" # CodeConnections의 예전 이름. 여기서는 그대로 쓴다.
      version          = "1"
      output_artifacts = ["SourceArtifact"] # 결과를 이 이름으로 저장

      configuration = {
        ConnectionArn    = aws_codeconnections_connection.github.arn
        FullRepositoryId = var.github_repository
        BranchName       = var.github_branch
        DetectChanges    = "true" # push를 감지해 자동으로 실행한다.
      }
    }
  }

  # ---------- 2단계 Build : 이미지를 빌드해 ECR에 올린다 ----------
  stage {
    name = "Build"

    action {
      name             = "Build"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      version          = "1"
      input_artifacts  = ["SourceArtifact"] # 1단계 결과를 받는다.
      output_artifacts = ["BuildArtifact"]

      configuration = {
        ProjectName = aws_codebuild_project.app.name
      }
    }
  }

  # ---------- 3단계 Deploy : ECS 서비스를 새 이미지로 바꾼다 ----------
  stage {
    name = "Deploy"

    action {
      name            = "Deploy"
      category        = "Deploy"
      owner           = "AWS"
      provider        = "ECS"
      version         = "1"
      input_artifacts = ["BuildArtifact"] # 2단계 결과를 받는다.

      configuration = {
        ClusterName = var.ecs_cluster_name
        ServiceName = var.ecs_service_name
        FileName    = "imagedefinitions.json" # 어떤 컨테이너를 어떤 이미지로 바꿀지 적힌 파일
      }
    }
  }

  # 파이프라인은 만들어지자마자 실행되므로 권한이 먼저 있어야 한다.
  depends_on = [aws_iam_role_policy.codepipeline]
}
