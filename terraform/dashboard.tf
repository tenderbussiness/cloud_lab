# ===== Лаба 2, завдання 3: дашборд CloudWatch =====

locals {
  region      = "eu-north-1"
  ecs_dims    = ["ClusterName", aws_ecs_cluster.main.name, "ServiceName", aws_ecs_service.app.name]
  alb_dim     = ["LoadBalancer", aws_lb.main.arn_suffix]
  dash_period = 60
}

resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "${var.project}-dashboard"

  dashboard_body = jsonencode({
    widgets = [
      {
        type = "metric", x = 0, y = 0, width = 12, height = 6
        properties = {
          title   = "1. Кількість задач ECS: Running vs Desired"
          region  = local.region
          period  = local.dash_period
          stat    = "Average"
          view    = "timeSeries"
          metrics = [
            concat(["ECS/ContainerInsights", "RunningTaskCount"], local.ecs_dims, [{ label = "Running" }]),
            concat(["ECS/ContainerInsights", "DesiredTaskCount"], local.ecs_dims, [{ label = "Desired" }]),
          ]
          yAxis = { left = { min = 0, max = var.autoscaling_max + 1 } }
        }
      },
      {
        type = "metric", x = 12, y = 0, width = 12, height = 6
        properties = {
          title   = "2. CPU сервісу, % (ціль масштабування ${var.autoscaling_cpu_target}%)"
          region  = local.region
          period  = local.dash_period
          view    = "timeSeries"
          metrics = [
            concat(["AWS/ECS", "CPUUtilization"], local.ecs_dims, [{ stat = "Average", label = "CPU avg" }]),
            concat(["AWS/ECS", "CPUUtilization"], local.ecs_dims, [{ stat = "Maximum", label = "CPU max" }]),
          ]
          annotations = {
            horizontal = [
              { label = "Ціль ${var.autoscaling_cpu_target}%", value = var.autoscaling_cpu_target },
              { label = "Alarm ${var.alarm_cpu_threshold}%", value = var.alarm_cpu_threshold, color = "#d62728" },
            ]
          }
          yAxis = { left = { min = 0, max = 100 } }
        }
      },
      {
        type = "metric", x = 0, y = 6, width = 8, height = 6
        properties = {
          title   = "3. Кількість запитів на ALB (за хвилину)"
          region  = local.region
          period  = local.dash_period
          stat    = "Sum"
          view    = "timeSeries"
          metrics = [concat(["AWS/ApplicationELB", "RequestCount"], local.alb_dim, [{ label = "Requests" }])]
        }
      },
      {
        type = "metric", x = 8, y = 6, width = 8, height = 6
        properties = {
          title   = "4. Час відповіді p95, с"
          region  = local.region
          period  = local.dash_period
          stat    = "p95"
          view    = "timeSeries"
          metrics = [concat(["AWS/ApplicationELB", "TargetResponseTime"], local.alb_dim, [{ label = "p95" }])]
        }
      },
      {
        type = "metric", x = 16, y = 6, width = 8, height = 6
        properties = {
          title   = "5. Помилки 5XX від застосунку"
          region  = local.region
          period  = local.dash_period
          stat    = "Sum"
          view    = "timeSeries"
          metrics = [concat(["AWS/ApplicationELB", "HTTPCode_Target_5XX_Count"], local.alb_dim, [{ label = "5XX" }])]
        }
      },
      {
        type = "metric", x = 0, y = 12, width = 24, height = 6
        properties = {
          title   = "6. Навантаження на базу RDS (для порівняння з кешем)"
          region  = local.region
          period  = local.dash_period
          view    = "timeSeries"
          metrics = [
            ["AWS/RDS", "CPUUtilization", "DBInstanceIdentifier", aws_db_instance.postgres.identifier, { stat = "Average", label = "RDS CPU %" }],
            ["AWS/RDS", "DatabaseConnections", "DBInstanceIdentifier", aws_db_instance.postgres.identifier, { stat = "Average", label = "Connections", yAxis = "right" }],
          ]
        }
      },
    ]
  })
}

output "dashboard_url" {
  value = "https://${local.region}.console.aws.amazon.com/cloudwatch/home?region=${local.region}#dashboards/dashboard/${aws_cloudwatch_dashboard.main.dashboard_name}"
}
