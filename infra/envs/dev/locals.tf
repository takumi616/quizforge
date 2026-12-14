data "aws_caller_identity" "current" {}

locals {
  name_prefix = "${var.project}-${var.env}"
  account_id  = data.aws_caller_identity.current.account_id

  # iam と ecs の循環依存を避けるため、ロググループ名と ARN はここで決める
  log_group_name = "/ecs/${local.name_prefix}"
  log_group_arn  = "arn:aws:logs:${var.aws_region}:${local.account_id}:log-group:${local.log_group_name}"

  # 推論プロファイル ID（jp. / apac. / global. 等のプレフィックス付き）から基盤モデル ID を取り出す
  chat_uses_inference_profile = can(regex("^(us|eu|apac|jp|au|global)\\.", var.bedrock_chat_model_id))
  chat_foundation_model_id    = replace(var.bedrock_chat_model_id, "/^(us|eu|apac|jp|au|global)\\./", "")

  # 推論プロファイルはリクエストを複数リージョンにルーティングするため、基盤モデルはリージョンをワイルドカードにする
  bedrock_resource_arns = concat(
    [
      "arn:aws:bedrock:${var.aws_region}::foundation-model/${var.bedrock_embedding_model_id}",
      "arn:aws:bedrock:*::foundation-model/${local.chat_foundation_model_id}",
    ],
    local.chat_uses_inference_profile ? [
      "arn:aws:bedrock:${var.aws_region}:${local.account_id}:inference-profile/${var.bedrock_chat_model_id}",
    ] : []
  )
}
