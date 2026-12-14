output "address" {
  description = "RDS エンドポイントのホスト名"
  value       = aws_db_instance.this.address
}

output "port" {
  value = aws_db_instance.this.port
}

output "db_name" {
  value = aws_db_instance.this.db_name
}

output "master_user_secret_arn" {
  description = "マスターユーザー認証情報（username / password）を持つシークレットの ARN"
  value       = aws_db_instance.this.master_user_secret[0].secret_arn
}
