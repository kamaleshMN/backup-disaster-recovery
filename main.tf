# --------------------------------
# Source S3 Bucket
# --------------------------------

resource "aws_s3_bucket" "source_bucket" {
  bucket = var.source_bucket
}

# --------------------------------
# Destination Backup Bucket
# --------------------------------

resource "aws_s3_bucket" "backup_bucket" {
  bucket = var.destination_bucket
}

# --------------------------------
# Enable Versioning
# --------------------------------

resource "aws_s3_bucket_versioning" "backup_versioning" {

  bucket = aws_s3_bucket.backup_bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}

# --------------------------------
# IAM Role for Lambda
# --------------------------------

resource "aws_iam_role" "lambda_role" {

  name = "backup_lambda_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Action = "sts:AssumeRole"

      Effect = "Allow"

      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })
}

# --------------------------------
# IAM Policy Attachments
# --------------------------------

resource "aws_iam_role_policy_attachment" "lambda_basic" {

  role = aws_iam_role.lambda_role.name

  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy_attachment" "s3_access" {

  role = aws_iam_role.lambda_role.name

  policy_arn = "arn:aws:iam::aws:policy/AmazonS3FullAccess"
}

# --------------------------------
# Lambda Function
# --------------------------------

resource "aws_lambda_function" "backup_function" {

  function_name = "backupRecoveryFunction"

  role = aws_iam_role.lambda_role.arn

  runtime = "python3.12"

  handler = "lambda_function.lambda_handler"

  filename = "backup.zip"

  source_code_hash = filebase64sha256("backup.zip")

  timeout = 60
}

# --------------------------------
# CloudWatch Scheduled Trigger
# --------------------------------

resource "aws_cloudwatch_event_rule" "daily_backup" {

  name = "daily-backup-rule"

  schedule_expression = "rate(1 day)"
}

resource "aws_cloudwatch_event_target" "lambda_target" {

  rule = aws_cloudwatch_event_rule.daily_backup.name

  target_id = "BackupLambda"

  arn = aws_lambda_function.backup_function.arn
}

resource "aws_lambda_permission" "allow_cloudwatch" {

  statement_id = "AllowExecutionFromCloudWatch"

  action = "lambda:InvokeFunction"

  function_name = aws_lambda_function.backup_function.function_name

  principal = "events.amazonaws.com"

  source_arn = aws_cloudwatch_event_rule.daily_backup.arn
}
