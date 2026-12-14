variable "name_prefix" {
  description = "リソース名のプレフィックス（例: quizforge-dev）"
  type        = string
}

variable "limit_amount_usd" {
  description = "月額予算（USD）"
  type        = number
}

variable "notification_emails" {
  description = "通知先メールアドレス"
  type        = list(string)
}
