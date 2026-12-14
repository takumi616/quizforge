variable "name_prefix" {
  description = "リソース名のプレフィックス（例: quizforge-dev）"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC の CIDR"
  type        = string
}

variable "public_subnets" {
  description = "Public Subnet の AZ と CIDR の対応"
  type        = map(string)
}

variable "private_subnets" {
  description = "Private Subnet の AZ と CIDR の対応"
  type        = map(string)
}

variable "allowed_cidr_blocks" {
  description = "ALB へのアクセスを許可する CIDR"
  type        = list(string)
}

variable "app_port" {
  description = "アプリケーションのコンテナポート"
  type        = number
}

variable "db_port" {
  description = "データベースのポート"
  type        = number
  default     = 5432
}
