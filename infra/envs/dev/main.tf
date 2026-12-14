module "network" {
  source = "../../modules/network"

  name_prefix         = local.name_prefix
  vpc_cidr            = var.vpc_cidr
  public_subnets      = var.public_subnets
  private_subnets     = var.private_subnets
  allowed_cidr_blocks = var.allowed_cidr_blocks
  app_port            = var.app_port
}

module "storage" {
  source = "../../modules/storage"

  name_prefix = local.name_prefix
  account_id  = local.account_id

  # dev は作り直せることを優先（ノートの原本は手元で管理し、s3 sync で再アップロードする）
  force_destroy = true
}

module "database" {
  source = "../../modules/database"

  name_prefix        = local.name_prefix
  subnet_ids         = module.network.private_subnet_ids
  security_group_ids = [module.network.rds_security_group_id]
  db_name            = var.db_name
  master_username    = var.db_username

  # dev のデータ（ベクトル）はノートから再生成できるためスナップショットは取らない
  skip_final_snapshot = true
}

module "ecr" {
  source = "../../modules/ecr"

  name_prefix = local.name_prefix

  # dev はイメージが残っていても削除できるようにする
  force_delete = true
}

module "iam" {
  source = "../../modules/iam"

  name_prefix           = local.name_prefix
  account_id            = local.account_id
  ecr_repository_arn    = module.ecr.repository_arn
  log_group_arn         = local.log_group_arn
  db_secret_arn         = module.database.master_user_secret_arn
  notes_bucket_arn      = module.storage.notes_bucket_arn
  bedrock_resource_arns = local.bedrock_resource_arns
}

module "ecs" {
  source = "../../modules/ecs"

  name_prefix           = local.name_prefix
  vpc_id                = module.network.vpc_id
  public_subnet_ids     = module.network.public_subnet_ids
  alb_security_group_id = module.network.alb_security_group_id
  ecs_security_group_id = module.network.ecs_security_group_id

  task_execution_role_arn = module.iam.task_execution_role_arn
  task_role_arn           = module.iam.task_role_arn
  image                   = "${module.ecr.repository_url}:${var.image_tag}"
  app_port                = var.app_port
  desired_count           = var.desired_count
  log_group_name          = local.log_group_name

  environment = {
    SPRING_DATASOURCE_URL      = "jdbc:postgresql://${module.database.address}:${module.database.port}/${module.database.db_name}?sslmode=require"
    AWS_REGION                 = var.aws_region
    NOTES_BUCKET               = module.storage.notes_bucket_name
    BEDROCK_CHAT_MODEL_ID      = var.bedrock_chat_model_id
    BEDROCK_EMBEDDING_MODEL_ID = var.bedrock_embedding_model_id
  }

  # RDS 管理シークレットは JSON（username / password）なのでキーを指定して取り出す
  secrets = {
    SPRING_DATASOURCE_USERNAME = "${module.database.master_user_secret_arn}:username::"
    SPRING_DATASOURCE_PASSWORD = "${module.database.master_user_secret_arn}:password::"
  }
}

module "budget" {
  source = "../../modules/budget"

  name_prefix         = local.name_prefix
  limit_amount_usd    = var.budget_limit_usd
  notification_emails = var.budget_notification_emails
}
