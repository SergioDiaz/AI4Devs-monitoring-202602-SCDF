output "datadog_dashboard_url" {
  description = "URL del dashboard creado en Datadog."
  value       = datadog_dashboard.ec2_dashboard.url
}

output "datadog_cpu_monitor_id" {
  description = "ID del monitor de CPU alta en Datadog."
  value       = datadog_monitor.ec2_high_cpu.id
}

output "datadog_aws_integration_role_name" {
  description = "Nombre del rol IAM usado por Datadog para asumir permisos en AWS."
  value       = local.datadog_integration_role_name
}

output "backend_instance_id" {
  description = "ID de la instancia EC2 del backend."
  value       = aws_instance.backend.id
}

output "frontend_instance_id" {
  description = "ID de la instancia EC2 del frontend."
  value       = aws_instance.frontend.id
}

output "backend_public_url" {
  description = "URL publica del backend."
  value       = "http://${aws_instance.backend.public_ip}:8080"
}

output "frontend_public_url" {
  description = "URL publica del frontend."
  value       = "http://${aws_instance.frontend.public_ip}:3000"
}

output "datadog_dashboard_full_url" {
  description = "URL completa del dashboard en Datadog US5."
  value       = "https://us5.datadoghq.com${datadog_dashboard.ec2_dashboard.url}"
}
