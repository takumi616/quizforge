variable "name_prefix" {
  description = "リソース名のプレフィックス（例: quizforge-dev）"
  type        = string
}

variable "subnet_ids" {
  description = "DB サブネットグループに使う Private Subnet の ID（2 AZ 以上）"
  type        = list(string)
}

variable "security_group_ids" {
  description = "RDS に付与するセキュリティグループ"
  type        = list(string)
}

variable "engine_version" {
  description = "PostgreSQL のバージョン"
  type        = string
  default     = "17"
}

variable "instance_class" {
  description = "インスタンスクラス"
  type        = string
  default     = "db.t4g.micro"
}

variable "allocated_storage" {
  description = "ストレージサイズ（GB）"
  type        = number
  default     = 20
}

variable "db_name" {
  description = "初期データベース名"
  type        = string
}

variable "master_username" {
  description = "マスターユーザー名"
  type        = string
}

variable "backup_retention_period" {
  description = "自動バックアップの保持日数"
  type        = number
  default     = 1
}

variable "skip_final_snapshot" {
  description = "削除時に最終スナップショットを取らない"
  type        = bool
  default     = false
}

variable "deletion_protection" {
  description = "削除保護"
  type        = bool
  default     = false
}
