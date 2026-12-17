# ===== Лаба 2, завдання 4: сповіщення =====
# CloudWatch Alarm -> SNS topic -> email. Лист приходить і при переході в ALARM, і при поверненні в OK.

resource "aws_sns_topic" "alerts" {
  name = "${var.project}-alerts"
}

# Підписка створюється лише якщо задано email. Після apply AWS надсилає лист
# «Subscription Confirmation»: потрібно натиснути Confirm subscription.
resource "aws_sns_topic_subscription" "email" {
  count     = var.alert_email == "" ? 0 : 1
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

# Основний alarm: середній CPU сервісу > 70% дві хвилини поспіль.
# Поріг вищий за ціль масштабування (60%): alarm означає «масштабування не встигає».
resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  alarm_name          = "${var.project}-cpu-high"
  alarm_description   = "ECS service CPU > ${var.alarm_cpu_threshold}% for 2 minutes: autoscaling is not keeping up"
  namespace           = "AWS/ECS"
  metric_name         = "CPUUtilization"
  dimensions          = { ClusterName = aws_ecs_cluster.main.name, ServiceName = aws_ecs_service.app.name }
  statistic           = "Average"
  period              = 60
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = var.alarm_cpu_threshold
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]
}

# Додатковий alarm: p95 часу відповіді > 500 мс (те, що відчуває користувач)
resource "aws_cloudwatch_metric_alarm" "latency_p95" {
  alarm_name          = "${var.project}-latency-p95"
  alarm_description   = "ALB target response time p95 > 500 ms for 2 minutes"
  namespace           = "AWS/ApplicationELB"
  metric_name         = "TargetResponseTime"
  dimensions          = { LoadBalancer = aws_lb.main.arn_suffix }
  extended_statistic  = "p95"
  period              = 60
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = 0.5
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]
}

output "sns_topic_arn" {
  value = aws_sns_topic.alerts.arn
}
