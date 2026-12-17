output "app_url" {
  description = "Публічна адреса застосунку (через ALB)"
  value       = "http://${aws_lb.main.dns_name}"
}

output "rds_endpoint" {
  description = "Адреса бази (доступна лише зсередини VPC)"
  value       = aws_db_instance.postgres.address
}

output "ecs_cluster" {
  value = aws_ecs_cluster.main.name
}

output "ecs_service" {
  value = aws_ecs_service.app.name
}

output "github_actions_role_arn" {
  description = "Роль для GitHub Actions (вставити в workflow)"
  value       = aws_iam_role.github_actions.arn
}
