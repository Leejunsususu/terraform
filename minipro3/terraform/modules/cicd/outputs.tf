output "connection_status" {
  description = "GitHub 연결 상태"
  value       = aws_codeconnections_connection.github.connection_status
}
