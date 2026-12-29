# =====================================================================
# connection.tf : AWS와 GitHub 연결
#
# 만든 직후에는 PENDING(보류) 상태다. GitHub 계정 주인이 직접 허락해야
# 하므로 콘솔에서 한 번 승인한다. 이 부분만 코드로 자동화할 수 없다.
#   개발자 도구 > 설정 > 연결 > myGitHub > 보류 중인 연결 업데이트
# =====================================================================

resource "aws_codeconnections_connection" "github" {
  name          = "myGitHub"
  provider_type = "GitHub"
}
