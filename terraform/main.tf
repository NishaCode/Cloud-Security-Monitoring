provider "aws" {
  region = "us-east-1"
}

# 1. Enable GuardDuty
resource "aws_guardduty_detector" "primary" {
  enable = true
}

# 2. S3 Bucket for CloudTrail logs
resource "aws_s3_bucket" "cloudtrail_logs" {
  bucket_prefix = "cloudtrail-sec-mon-"
  force_destroy = true
}

resource "aws_s3_bucket_policy" "cloudtrail_logs_policy" {
  bucket = aws_s3_bucket.cloudtrail_logs.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AWSCloudTrailAclCheck"
        Effect = "Allow"
        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }
        Action   = "s3:GetBucketAcl"
        Resource = aws_s3_bucket.cloudtrail_logs.arn
      },
      {
        Sid    = "AWSCloudTrailWrite"
        Effect = "Allow"
        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }
        Action   = "s3:PutObject"
        Resource = "${aws_s3_bucket.cloudtrail_logs.arn}/AWSLogs/*"
        Condition = {
          StringEquals = {
            "s3:x-amz-acl" = "bucket-owner-full-control"
          }
        }
      }
    ]
  })
}

# 3. CloudTrail setup
resource "aws_cloudtrail" "security_trail" {
  name                          = "security-monitoring-trail"
  s3_bucket_name                = aws_s3_bucket.cloudtrail_logs.id
  include_global_service_events = true
  is_multi_region_trail         = true
  enable_log_file_validation    = true

  depends_on = [aws_s3_bucket_policy.cloudtrail_logs_policy]
}

# 4. Lambda Function for Alerts
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "${path.module}/../src/lambda_function.py"
  output_path = "${path.module}/lambda_function.zip"
}

resource "aws_iam_role" "lambda_role" {
  name = "security_monitoring_lambda_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_lambda_function" "security_alert_lambda" {
  filename         = data.archive_file.lambda_zip.output_path
  function_name    = "SecurityAlertProcessor"
  role             = aws_iam_role.lambda_role.arn
  handler          = "lambda_function.lambda_handler"
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
  runtime          = "python3.9"
}

# 5. EventBridge Rules
# Rule for GuardDuty Findings
resource "aws_cloudwatch_event_rule" "guardduty_findings" {
  name        = "guardduty-findings-rule"
  description = "Triggers Lambda on GuardDuty findings"

  event_pattern = jsonencode({
    source      = ["aws.guardduty"]
    detail-type = ["GuardDuty Finding"]
  })
}

resource "aws_cloudwatch_event_target" "guardduty_target" {
  rule      = aws_cloudwatch_event_rule.guardduty_findings.name
  target_id = "SendToLambda"
  arn       = aws_lambda_function.security_alert_lambda.arn
}

# Rule for Failed Console Logins
resource "aws_cloudwatch_event_rule" "failed_logins" {
  name        = "failed-console-logins-rule"
  description = "Triggers Lambda on failed AWS Management Console logins"

  event_pattern = jsonencode({
    source      = ["aws.signin"]
    detail-type = ["AWS Console Sign In via CloudTrail"]
    detail = {
      responseElements = {
        ConsoleLogin = ["Failure"]
      }
    }
  })
}

resource "aws_cloudwatch_event_target" "failed_login_target" {
  rule      = aws_cloudwatch_event_rule.failed_logins.name
  target_id = "SendToLambda"
  arn       = aws_lambda_function.security_alert_lambda.arn
}

# Rule for S3 Misconfiguration (e.g. modifying public access block or policies)
resource "aws_cloudwatch_event_rule" "s3_misconfiguration" {
  name        = "s3-misconfiguration-rule"
  description = "Triggers Lambda on S3 bucket misconfigurations"

  event_pattern = jsonencode({
    source      = ["aws.s3"]
    detail-type = ["AWS API Call via CloudTrail"]
    detail = {
      eventName = ["PutBucketAcl", "PutBucketPolicy", "DeleteBucketPublicAccessBlock"]
    }
  })
}

resource "aws_cloudwatch_event_target" "s3_misconfiguration_target" {
  rule      = aws_cloudwatch_event_rule.s3_misconfiguration.name
  target_id = "SendToLambda"
  arn       = aws_lambda_function.security_alert_lambda.arn
}

# Permissions for EventBridge to invoke Lambda
resource "aws_lambda_permission" "allow_eventbridge_guardduty" {
  statement_id  = "AllowExecutionFromEventBridgeGuardDuty"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.security_alert_lambda.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.guardduty_findings.arn
}

resource "aws_lambda_permission" "allow_eventbridge_failed_login" {
  statement_id  = "AllowExecutionFromEventBridgeFailedLogin"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.security_alert_lambda.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.failed_logins.arn
}

resource "aws_lambda_permission" "allow_eventbridge_s3_misconfiguration" {
  statement_id  = "AllowExecutionFromEventBridgeS3Misconfig"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.security_alert_lambda.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.s3_misconfiguration.arn
}
