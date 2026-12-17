# Cloud Lab: Spring Boot REST API в AWS

REST API для автомобілів (`/api/cars`) на Spring Boot 3.5 / Java 25 з PostgreSQL.
Локально запускається в Docker Compose, у хмарі розгорнутий в AWS (регіон `eu-north-1`, Стокгольм)
повністю через Terraform, деплой автоматичний через GitHub Actions.

## Архітектура

```
Інтернет ──HTTP:80──> ALB (публічні підмережі)
                        │  health check GET /api/cars
                        ▼
              ECS Fargate задача (порт 8080, образ з ECR)
                        │  5432
                        ▼
              RDS PostgreSQL 17 (приватні підмережі, без доступу з інтернету)

GitHub push у main ──> GitHub Actions ──OIDC──> ECR (образ) ──> ECS (новий деплой)
```

| Завдання | Що зроблено | Файли |
|---|---|---|
| 1. Docker | Багатоетапний Dockerfile (JDK для збірки, JRE для запуску, не-root користувач); Compose з Postgres, volume і healthcheck; секрети в `.env` | `Dockerfile`, `compose.yaml` |
| 2. Terraform | Провайдер AWS, ECR, RDS PostgreSQL, ECS Fargate (кластер, task definition, сервіс), CloudWatch Logs | `terraform/*.tf` |
| 3. Мережа | VPC `10.0.0.0/16`, 2 публічні + 2 приватні підмережі у двох AZ, Internet Gateway; ланцюжок security groups: інтернет → ALB → застосунок → база | `terraform/network.tf` |
| 4. Балансувальник | Application Load Balancer, target group типу `ip`, health check `/api/cars` | `terraform/alb.tf` |
| 5. CI/CD | GitHub Actions: збірка образу, push в ECR, `force-new-deployment` в ECS; доступ через OIDC-роль без збережених ключів | `.github/workflows/deploy.yml`, `terraform/github-oidc.tf` |

### Безпека
- Пароль бази генерує Terraform (`random_password`), зберігається в SSM Parameter Store як `SecureString` і передається в контейнер як секрет ECS.
- База в приватних підмережах, `publicly_accessible = false`, порт 5432 відкритий лише для security group застосунку.
- Контейнери приймають трафік лише від ALB.
- GitHub Actions отримує тимчасові ключі через OIDC, роль обмежена гілкою `main` цього репозиторію й одним ECR-репозиторієм та ECS-сервісом.
- Terraform state і `.env` у `.gitignore`.

### Економія
NAT Gateway не використовується (≈ $35/міс): ECS-задачі стоять у публічних підмережах з публічною IP,
але вхідний трафік до них дозволений лише з ALB. ECR зберігає лише 5 останніх образів.

## Лабораторна 2: масштабування, моніторинг, кешування

| Завдання | Що зроблено | Документ |
|---|---|---|
| 1. Автомасштабування | Target tracking за CPU 60 %, 1–3 задачі, cooldown 60/180 с | [docs/AUTOSCALING.md](docs/AUTOSCALING.md) |
| 2. Тест навантаження | k6: 1 POST + 9 GET, 2.5 хв ramp-up, 5 хв steady, 2 хв ramp-down | [docs/LOADTEST.md](docs/LOADTEST.md) |
| 3. Моніторинг | Дашборд CloudWatch (6 графіків), Container Insights | [terraform/dashboard.tf](terraform/dashboard.tf) |
| 4. Сповіщення | Alarm CPU > 70 % і p95 > 500 мс → SNS → email | [docs/ALERTS.md](docs/ALERTS.md) |
| 5. Кешування | Redis-sidecar, cache-aside, TTL 30 с: p95 −46 %, звернень до БД −86 % | [docs/CACHE.md](docs/CACHE.md) |

```bash
VUS=130 LABEL=cache ./loadtest/run.sh   # тест навантаження однією командою
```

## Локальний запуск (Docker Compose)

```bash
cp .env.example .env   # заповнити POSTGRES_DB, POSTGRES_USER, POSTGRES_PASSWORD
docker compose up --build
curl http://localhost:8080/api/cars
```

## Розгортання в AWS

Потрібно: AWS CLI (`aws configure`, регіон `eu-north-1`), Terraform ≥ 1.5.

```bash
cd terraform
terraform init
terraform plan
terraform apply
terraform output app_url      # публічна адреса застосунку
```

Після цього кожен `git push` у `main` автоматично збирає новий образ і перезапускає сервіс.
Перший образ можна запустити вручну: вкладка **Actions → Build and deploy to ECS → Run workflow**.

### Перевірка
```bash
APP=$(terraform -chdir=terraform output -raw app_url)
curl $APP/api/cars
curl -X POST $APP/api/cars -H 'Content-Type: application/json' -d '{"brand":"Toyota","model":"Corolla","year":2020,"price":15000}'
```

## Видалення ресурсів

```bash
cd terraform
terraform destroy
```
