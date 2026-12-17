# ===== Керована база PostgreSQL (RDS) у приватних підмережах =====

# Пароль генерує Terraform: його немає ні в коді, ні в git
resource "random_password" "db" {
  length  = 24
  special = false
}

resource "aws_db_subnet_group" "main" {
  name       = "${var.project}-db-subnets"
  subnet_ids = aws_subnet.private[*].id
}

resource "aws_db_instance" "postgres" {
  identifier     = "${var.project}-db"
  engine         = "postgres"
  engine_version = "17"
  instance_class = "db.t4g.micro"

  allocated_storage = 20
  storage_type      = "gp3"
  storage_encrypted = true

  db_name  = var.db_name
  username = var.db_username
  password = random_password.db.result

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.db.id]
  publicly_accessible    = false # база недоступна з інтернету
  multi_az               = false

  backup_retention_period = 1
  skip_final_snapshot     = true # лабораторна: destroy без фінального знімка
  deletion_protection     = false
  apply_immediately       = true
}

# Пароль кладемо в SSM Parameter Store (SecureString, безкоштовно),
# ECS передає його в контейнер як секрет, а не відкритим текстом
resource "aws_ssm_parameter" "db_password" {
  name  = "/${var.project}/db_password"
  type  = "SecureString"
  value = random_password.db.result
}
