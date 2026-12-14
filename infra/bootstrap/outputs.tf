output "tfstate_bucket_name" {
  description = "envs/*/backend.hcl の bucket に設定する値"
  value       = aws_s3_bucket.tfstate.bucket
}
