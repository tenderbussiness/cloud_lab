# Приватний реєстр Docker-образів (ECR) для бекенду
resource "aws_ecr_repository" "backend" {
  name                 = "cloud-lab-backend"
  image_tag_mutability = "MUTABLE" # можна перезаписувати тег latest
  force_delete         = true      # terraform destroy видалить репозиторій разом з образами

  image_scanning_configuration {
    scan_on_push = true # AWS перевіряє образ на вразливості при кожному push
  }
}

# Правило очистки: зберігати лише 5 останніх образів
resource "aws_ecr_lifecycle_policy" "backend" {
  repository = aws_ecr_repository.backend.name

  policy = jsonencode({
    rules = [{
      rulePriority = 1
      description  = "Keep last 5 images"
      selection = {
        tagStatus   = "any"
        countType   = "imageCountMoreThan"
        countNumber = 5
      }
      action = { type = "expire" }
    }]
  })
}

# Адреса репозиторію: сюди пушимо образ
output "ecr_repository_url" {
  value = aws_ecr_repository.backend.repository_url
}
