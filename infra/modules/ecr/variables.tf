variable "name_prefix" {
  description = "リソース名のプレフィックス（例: quizforge-dev）"
  type        = string
}

variable "force_delete" {
  description = "イメージが残っていてもリポジトリを削除できるようにする"
  type        = bool
  default     = false
}

variable "keep_image_count" {
  description = "保持するイメージ数"
  type        = number
  default     = 10
}
