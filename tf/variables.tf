variable "aws_region" {
  description = "Region AWS donde se desplegaran las instancias y recursos de soporte."
  type        = string
  default     = "us-east-1"
}

variable "datadog_api_key" {
  description = "API key de Datadog. Definir con TF_VAR_datadog_api_key."
  type        = string
  sensitive   = true
}

variable "datadog_app_key" {
  description = "Application key de Datadog. Definir con TF_VAR_datadog_app_key."
  type        = string
  sensitive   = true
}

variable "datadog_site" {
  description = "Sitio Datadog usado por el agente. Para este ejercicio se usa US5."
  type        = string
  default     = "us5.datadoghq.com"
}

variable "datadog_api_url" {
  description = "Endpoint API de Datadog correspondiente al sitio configurado."
  type        = string
  default     = "https://api.us5.datadoghq.com"
}

variable "datadog_aws_principal_account_id" {
  description = "Account ID de Datadog para la relacion de confianza AWS. El valor por defecto corresponde a US5."
  type        = string
  default     = "412381753143"
}

variable "datadog_env" {
  description = "Etiqueta de ambiente enviada a Datadog."
  type        = string
  default     = "dev"
}

variable "datadog_service_prefix" {
  description = "Prefijo comun para tags, dashboard y recursos de monitorizacion."
  type        = string
  default     = "lti-project"
}

variable "datadog_cpu_alert_threshold" {
  description = "Umbral critico de CPU EC2 para el monitor de Datadog."
  type        = number
  default     = 80
}

variable "datadog_cpu_warning_threshold" {
  description = "Umbral de warning de CPU EC2 para el monitor de Datadog."
  type        = number
  default     = 70
}

variable "datadog_monitor_notify" {
  description = "Destino opcional para notificaciones de monitores, por ejemplo @slack-canal o un email."
  type        = string
  default     = ""
}
