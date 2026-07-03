# Pasos para dejar y subir el ejercicio Datadog-AWS

Esta guia resume que debe quedar configurado, como validar el ejercicio y como subirlo al repositorio.

## 1. Verificar variables locales

El archivo `.env` debe existir solo localmente y no debe subirse al repositorio.

Debe contener, como minimo:

```env
AWS_ACCESS_KEY_ID=...
AWS_SECRET_ACCESS_KEY=...
AWS_DEFAULT_REGION=us-east-1
TF_VAR_datadog_api_key=...
TF_VAR_datadog_app_key=...
```

Validar que Git no va a subir secretos:

```powershell
git status --short
git check-ignore .env
git check-ignore tf/terraform.tfstate
```

## 2. Validar Terraform

Desde la carpeta `tf`:

```powershell
cd F:\aspis\SergioCursos\AI4Devs-monitoring-202602-ro\tf
terraform init
terraform fmt -recursive
terraform validate
terraform plan
```

El `terraform plan` final debe indicar:

```text
No changes. Your infrastructure matches the configuration.
```

Si no hay infraestructura creada todavia, ejecutar:

```powershell
terraform apply
```

## 3. Validar salidas del despliegue

Consultar outputs:

```powershell
terraform output
```

Debes ver valores similares a:

```text
backend_public_url
frontend_public_url
datadog_dashboard_full_url
datadog_cpu_monitor_id
datadog_aws_integration_role_name
```

Probar backend y frontend:

```powershell
Invoke-WebRequest (terraform output -raw backend_public_url) -UseBasicParsing
Invoke-WebRequest (terraform output -raw frontend_public_url) -UseBasicParsing
```

Ambos deben responder `HTTP 200`.

## 4. Revisar Datadog

Abrir el dashboard:

```text
https://us5.datadoghq.com/dashboard/cf6-9hx-mib/aws-ec2-monitoring---lti-project
```

En Datadog revisar:

- Dashboard: `AWS EC2 Monitoring - lti-project`
- Hosts: filtrar por `project:lti-project`
- Monitor: buscar `[dev] AWS EC2 CPU alta - lti-project`

Nota: las metricas del agente (`system.cpu.*`, `system.mem.*`) deben aparecer primero. Las metricas AWS `aws.ec2.*` pueden tardar mas porque dependen de la sincronizacion CloudWatch-Datadog.

## 5. Capturas para la entrega

Guardar capturas en una carpeta de documentacion, por ejemplo:

```text
docs/datadog-dashboard.png
docs/datadog-monitor.png
docs/datadog-hosts.png
```

Capturas recomendadas:

- Dashboard de Datadog.
- Monitor/alerta de CPU alta.
- Hosts con filtro `project:lti-project`.
- Opcional: salida de `terraform output`.

## 6. Revisar archivos requeridos

Antes de subir, confirmar que existen:

```text
README.md
prompts/datadog-aws-prompts.md
tf/provider.tf
tf/datadog.tf
tf/dashboard.tf
tf/network.tf
tf/s3.tf
tf/ec2.tf
tf/outputs.tf
tf/scripts/backend_user_data.sh
tf/scripts/frontend_user_data.sh
```

El README debe explicar:

- Cambios realizados.
- Como configurar variables.
- Como ejecutar Terraform.
- Que capturas se deben adjuntar.
- Desafios encontrados.

## 7. Preparar commit

Desde la raiz del repo:

```powershell
cd F:\aspis\SergioCursos\AI4Devs-monitoring-202602-ro
git status
git diff --check
git add README.md prompts/datadog-aws-prompts.md PASOS_ENTREGA_DATADOG.md tf backend/jest.config.js .env.example .gitignore
git commit -m "Add Datadog AWS monitoring setup"
```

No agregar:

```text
.env
tf/terraform.tfstate
tf/terraform.tfstate.backup
tf/.terraform/
tf/tfplan
tf/terraform-*.log
```

## 8. Subir rama y crear Pull Request

Solo hacerlo con una cuenta que tenga permisos sobre el repositorio o desde tu fork.

```powershell
git branch
git push -u origin ro-datadog-monitoring
```

Luego abrir Pull Request hacia `main`.

Titulo sugerido:

```text
Add Datadog AWS monitoring integration
```

Descripcion sugerida:

```md
## Cambios
- Agrega proveedor Datadog y variables sensibles.
- Configura integracion AWS-Datadog con rol IAM.
- Instala Datadog Agent en EC2 desde user_data.
- Crea dashboard y monitor de CPU alta.
- Agrega VPC publica propia y empaquetado con archive provider.

## Validaciones
- terraform fmt
- terraform validate
- terraform plan sin cambios
- backend HTTP 200
- frontend HTTP 200
- Datadog dashboard creado
- Datadog monitor creado
- Hosts visibles con project:lti-project

## Evidencia
- Adjuntar capturas del dashboard, monitor y hosts.
```

## 9. Mantener o destruir infraestructura

Para que el evaluador pueda revisar, dejar la infraestructura activa hasta que termine la revision.

Cuando ya no se necesite:

```powershell
cd F:\aspis\SergioCursos\AI4Devs-monitoring-202602-ro\tf
terraform destroy
```

