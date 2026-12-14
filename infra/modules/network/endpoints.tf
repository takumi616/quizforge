data "aws_region" "current" {}

# S3 への通信を VPC 内で完結させる（Gateway 型は無料）
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.this.id
  service_name      = "com.amazonaws.${data.aws_region.current.region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids = [
    aws_route_table.public.id,
    aws_route_table.private.id,
  ]

  tags = {
    Name = "${var.name_prefix}-s3-endpoint"
  }
}
