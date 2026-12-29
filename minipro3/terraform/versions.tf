# =====================================================================
# versions.tf : Terraform과 AWS 프로바이더의 버전, 접속 리전을 정한다.
# =====================================================================

terraform {
  # 이 코드를 실행할 수 있는 Terraform 최소 버전
  required_version = ">= 1.5.0"

  # 프로바이더: Terraform이 AWS API를 호출할 때 쓰는 플러그인
  # terraform init을 실행하면 자동으로 내려받는다.
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0" # 6.x 버전만 사용 (7.0부터는 사용하지 않음)
    }
  }
}

# 로그인 정보는 코드에 적지 않는다. aws configure로 저장한 값을 자동으로 읽는다.
provider "aws" {
  region = var.region

  # 모든 리소스에 공통 태그를 붙여 콘솔에서 찾기 쉽게 한다.
  default_tags {
    tags = {
      Project   = "miniproject3"
      ManagedBy = "Terraform"
    }
  }
}
