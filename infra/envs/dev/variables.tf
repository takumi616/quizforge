variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-northeast-1"
}

variable "project" {
  description = "プロジェクト名"
  type        = string
  default     = "quizforge"
}

variable "env" {
  description = "環境名"
  type        = string
  default     = "dev"
}

# --- Network ---
variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "public_subnets" {
  description = "AZ => CIDR"
  type        = map(string)
  default = {
    "ap-northeast-1a" = "10.0.0.0/24"
    "ap-northeast-1c" = "10.0.1.0/24"
  }
}

variable "private_subnets" {
  description = "AZ => CIDR"
  type        = map(string)
  default = {
    "ap-northeast-1a" = "10.0.10.0/24"
    "ap-northeast-1c" = "10.0.11.0/24"
  }
}

variable "allowed_cidr_blocks" {
  description = "ALB へのアクセスを許可する CIDR（自分のグローバル IP/32 など）"
  type        = list(string)

  validation {
    condition     = length(var.allowed_cidr_blocks) > 0 && !contains(var.allowed_cidr_blocks, "0.0.0.0/0")
    error_message = "allowed_cidr_blocks には 0.0.0.0/0 以外の CIDR を 1 つ以上指定してください。"
  }
}

# --- App ---
variable "app_port" {
  type    = number
  default = 8080
}

variable "image_tag" {
  description = "デプロイするコンテナイメージのタグ（ECR は IMMUTABLE のため latest は使わない）"
  type        = string
}

variable "desired_count" {
  description = "ECS タスク数（使わないときは 0）"
  type        = number
  default     = 1
}

# --- Database ---
variable "db_name" {
  type    = string
  default = "quizforge"
}

variable "db_username" {
  type    = string
  default = "quizforge"
}

# --- Bedrock ---
variable "bedrock_embedding_model_id" {
  description = "埋め込みモデル ID"
  type        = string
  default     = "amazon.titan-embed-text-v2:0"
}

variable "bedrock_chat_model_id" {
  description = "クイズ生成に使う Claude のモデル ID または推論プロファイル ID（例: jp.anthropic.claude-...）"
  type        = string
}

# --- Budget ---
variable "budget_limit_usd" {
  description = "月額予算（USD）"
  type        = number
  default     = 50
}

variable "budget_notification_emails" {
  description = "予算アラートの通知先"
  type        = list(string)
}
