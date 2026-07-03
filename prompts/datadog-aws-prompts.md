# Prompts utilizados para Datadog y AWS

## Prompt 1: Integracion AWS-Datadog con Terraform

Actua como Site Reliability Engineer especializado en observabilidad e infraestructura como codigo. Necesito extender un proyecto Terraform existente en AWS para configurar la integracion Datadog-AWS. Usa el proveedor oficial de Datadog, el sitio `us5.datadoghq.com`, credenciales por variables de entorno `TF_VAR_datadog_api_key` y `TF_VAR_datadog_app_key`, y crea el rol IAM con relacion de confianza para Datadog siguiendo buenas practicas. No hardcodees secretos y usa `aws_caller_identity` para obtener automaticamente el AWS Account ID.

## Prompt 2: Agente Datadog en EC2

Modifica los scripts `user_data` de las instancias EC2 Amazon Linux para instalar Datadog Agent 7. El script debe recibir `DD_API_KEY`, `DD_SITE`, ambiente, proyecto y servicio desde variables de Terraform. Agrega tags consistentes (`env`, `project`, `service`, `role`) para que las metricas del agente puedan filtrarse en Datadog. Mantiene el despliegue Docker existente de backend y frontend.

## Prompt 3: Dashboard y alerta

Crea con Terraform un dashboard Datadog para visualizar metricas clave de EC2: CPU, network in, network out, EBS read/write y metricas del agente por host. Agrega variables de plantilla para `env` y `project`. Crea tambien un monitor de alerta para CPU alta usando `aws.ec2.cpuutilization`, con warning en 70%, critico en 80% y `evaluation_delay` para compensar la latencia de CloudWatch.

## Prompt 4: Revision de seguridad y mantenibilidad

Revisa la configuracion para eliminar secretos hardcodeados, separar proveedores, variables, integracion y dashboard en archivos Terraform dedicados, agregar outputs utiles, ignorar archivos locales sensibles como `.env`, `*.tfstate` y `*.tfvars`, y documentar los pasos para inicializar, validar y aplicar Terraform.
