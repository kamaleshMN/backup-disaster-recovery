output "source_bucket" {
  value = aws_s3_bucket.source_bucket.bucket
}

output "backup_bucket" {
  value = aws_s3_bucket.backup_bucket.bucket
}

output "lambda_function" {
  value = aws_lambda_function.backup_function.function_name
}
