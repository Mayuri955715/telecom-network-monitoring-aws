# SNS topic for CloudWatch alarm notifications
resource "aws_sns_topic" "telecom_alerts" {
  name = "telecom-cloudwatch-alerts"
}

# Optional email subscription
resource "aws_sns_topic_subscription" "email_alerts" {
  count     = var.alarm_email != "" ? 1 : 0
  topic_arn = aws_sns_topic.telecom_alerts.arn
  protocol  = "email"
  endpoint  = var.alarm_email
}

# Monitor CPU utilization of the Nginx EC2 instance
resource "aws_cloudwatch_metric_alarm" "nginx_high_cpu" {
  alarm_name          = "Telecom-Nginx-High-CPU"
  alarm_description   = "Alert when Nginx EC2 CPU utilization exceeds 80%"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = 80

  dimensions = {
    InstanceId = aws_instance.nginx.id
  }

  alarm_actions = var.alarm_email != "" ? [
    aws_sns_topic.telecom_alerts.arn
  ] : []
}
