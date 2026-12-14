variable "name_prefix" {
  description = "リソース名のプレフィックス（例: quizforge-dev）"
  type        = string
}

variable "account_id" {
  description = "AWS アカウント ID（AssumeRole の confused deputy 対策に使用）"
  type        = string
}

variable "ecr_repository_arn" {
  description = "アプリのイメージを格納する ECR リポジトリの ARN"
  type        = string
}

variable "log_group_arn" {
  description = "ECS タスクのロググループ ARN"
  type        = string
}

variable "db_secret_arn" {
  description = "DB 認証情報シークレットの ARN"
  type        = string
}

variable "notes_bucket_arn" {
  description = "学習ノートバケットの ARN"
  type        = string
}

variable "bedrock_resource_arns" {
  description = "InvokeModel を許可する Bedrock のモデル / 推論プロファイルの ARN"
  type        = list(string)
}
