variable "name_prefix" {
  description = "リソース名のプレフィックス（例: quizforge-dev）"
  type        = string
}

# --- Network ---
variable "vpc_id" {
  type = string
}

variable "public_subnet_ids" {
  description = "ALB と ECS タスクを配置する Public Subnet"
  type        = list(string)
}

variable "alb_security_group_id" {
  type = string
}

variable "ecs_security_group_id" {
  type = string
}

# --- Task ---
variable "task_execution_role_arn" {
  type = string
}

variable "task_role_arn" {
  type = string
}

variable "image" {
  description = "コンテナイメージ（リポジトリ URL:タグ）"
  type        = string
}

variable "cpu" {
  description = "タスクの CPU ユニット"
  type        = number
  default     = 256
}

variable "memory" {
  description = "タスクのメモリ（MiB）"
  type        = number
  default     = 1024
}

variable "app_port" {
  description = "コンテナポート"
  type        = number
}

variable "environment" {
  description = "コンテナに渡す環境変数"
  type        = map(string)
  default     = {}
}

variable "secrets" {
  description = "コンテナに渡すシークレット（環境変数名 => Secrets Manager の valueFrom）"
  type        = map(string)
  default     = {}
}

# --- Service ---
variable "desired_count" {
  description = "起動するタスク数（使わないときは 0）"
  type        = number
  default     = 1
}

variable "health_check_path" {
  description = "ALB ヘルスチェックのパス"
  type        = string
  default     = "/actuator/health"
}

# --- Logs ---
variable "log_group_name" {
  type = string
}

variable "log_retention_days" {
  type    = number
  default = 7
}
