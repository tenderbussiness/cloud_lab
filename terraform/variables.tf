variable "project" {
  description = "Префікс для назв усіх ресурсів"
  type        = string
  default     = "cloud-lab"
}

variable "db_name" {
  description = "Назва бази даних PostgreSQL"
  type        = string
  default     = "cloud_lab"
}

variable "db_username" {
  description = "Головний користувач бази"
  type        = string
  default     = "cloud_user"
}

variable "github_repo" {
  description = "Репозиторій GitHub (owner/name), якому дозволено деплой через OIDC"
  type        = string
  default     = "tenderbussiness/cloud_lab"
}

variable "github_repo_with_ids" {
  description = "Той самий репозиторій у форматі sub-claim з ID: owner@<owner_id>/name@<repo_id>"
  type        = string
  default     = "tenderbussiness@99246700/cloud_lab@1497730238"
}

variable "autoscaling_min" {
  description = "Мінімальна кількість задач ECS"
  type        = number
  default     = 1
}

variable "autoscaling_max" {
  description = "Максимальна кількість задач ECS"
  type        = number
  default     = 3
}

variable "autoscaling_cpu_target" {
  description = "Цільовий середній CPU сервісу, %"
  type        = number
  default     = 60
}

variable "alarm_cpu_threshold" {
  description = "Поріг CPU для alarm, %"
  type        = number
  default     = 70
}

variable "alert_email" {
  description = "Email для сповіщень SNS (задається в terraform.tfvars, не в git)"
  type        = string
  default     = ""
}

variable "cache_enabled" {
  description = "Чи вмикати Redis-кеш (false - прогін без кешу для порівняння)"
  type        = bool
  default     = true
}

variable "cache_ttl_seconds" {
  description = "TTL записів у кеші, с"
  type        = number
  default     = 30
}

variable "container_port" {
  description = "Порт, на якому слухає Spring Boot"
  type        = number
  default     = 8080
}
