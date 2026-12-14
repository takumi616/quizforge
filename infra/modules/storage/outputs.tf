output "notes_bucket_name" {
  value = aws_s3_bucket.notes.bucket
}

output "notes_bucket_arn" {
  value = aws_s3_bucket.notes.arn
}
