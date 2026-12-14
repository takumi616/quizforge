resource "aws_ecs_cluster" "this" {
  name = "${var.name_prefix}-cluster"

  # Container Insights は追加料金がかかるため無効
  setting {
    name  = "containerInsights"
    value = "disabled"
  }
}
