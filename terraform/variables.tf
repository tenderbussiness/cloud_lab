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

variable "container_port" {
  description = "Порт, на якому слухає Spring Boot"
  type        = number
  default     = 8080
}
