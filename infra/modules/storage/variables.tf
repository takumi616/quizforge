variable "name_prefix" {
  description = "リソース名のプレフィックス（例: quizforge-dev）"
  type        = string
}

variable "force_destroy" {
  description = "オブジェクトが残っていてもバケットを削除できるようにする"
  type        = bool
  default     = false
}

variable "account_id" {
  description = "AWS アカウント ID（バケット名の一意化に使用）"
  type        = string
}
