# Alarm 1: the function ran but crashed
resource "aws_cloudwatch_metric_alarm" "lambda_errors" {
  alarm_name          = "cloud-auto-remediation-errors"
  alarm_description   = "Remediation Lambda failed. Buckets may be exposed."
  namespace           = "AWS/Lambda"
  metric_name         = "Errors"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]

  dimensions = {
    FunctionName = aws_lambda_function.remediation.function_name
  }
}

# Alarm 2: the function stopped running at all
resource "aws_cloudwatch_metric_alarm" "lambda_not_running" {
  alarm_name          = "cloud-auto-remediation-not-running"
  alarm_description   = "Remediation Lambda has not run for 15 minutes."
  namespace           = "AWS/Lambda"
  metric_name         = "Invocations"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 3
  threshold           = 1
  comparison_operator = "LessThanThreshold"
  treat_missing_data  = "breaching" # no data means it isn't running
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]

  dimensions = {
    FunctionName = aws_lambda_function.remediation.function_name
  }
}