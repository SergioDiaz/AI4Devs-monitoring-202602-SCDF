data "aws_caller_identity" "current" {}

data "datadog_integration_aws_iam_permissions" "datadog_permissions" {}

locals {
  datadog_integration_role_name = "${var.datadog_service_prefix}-datadog-integration-role"
  datadog_metric_scope          = "project:${var.datadog_service_prefix},env:${var.datadog_env}"

  datadog_tags = [
    "env:${var.datadog_env}",
    "project:${var.datadog_service_prefix}",
    "managed_by:terraform"
  ]

  datadog_permission_sizes = [
    for permission in data.datadog_integration_aws_iam_permissions.datadog_permissions.iam_permissions :
    length(permission) + 3
  ]

  datadog_cumulative_permission_sizes = [
    for i in range(length(local.datadog_permission_sizes)) :
    sum(slice(local.datadog_permission_sizes, 0, i + 1))
  ]

  datadog_permission_chunk_size = 5900

  datadog_permission_chunk_assignments = [
    for cumulative_size in local.datadog_cumulative_permission_sizes :
    floor(cumulative_size / local.datadog_permission_chunk_size)
  ]

  datadog_permission_chunk_numbers = distinct(local.datadog_permission_chunk_assignments)

  datadog_permission_chunks = [
    for chunk_number in local.datadog_permission_chunk_numbers : [
      for i, permission in data.datadog_integration_aws_iam_permissions.datadog_permissions.iam_permissions :
      permission if local.datadog_permission_chunk_assignments[i] == chunk_number
    ]
  ]
}

data "aws_iam_policy_document" "datadog_aws_integration_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${var.datadog_aws_principal_account_id}:root"]
    }

    condition {
      test     = "StringEquals"
      variable = "sts:ExternalId"
      values = [
        datadog_integration_aws_account.datadog_integration.auth_config.aws_auth_config_role.external_id
      ]
    }
  }
}

data "aws_iam_policy_document" "datadog_aws_integration" {
  count = length(local.datadog_permission_chunks)

  statement {
    actions   = local.datadog_permission_chunks[count.index]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "datadog_aws_integration" {
  count = length(local.datadog_permission_chunks)

  name        = "${var.datadog_service_prefix}-datadog-integration-${count.index + 1}"
  description = "Permisos para que Datadog recolecte metricas y metadatos desde AWS."
  policy      = data.aws_iam_policy_document.datadog_aws_integration[count.index].json
}

resource "aws_iam_role" "datadog_aws_integration" {
  name               = local.datadog_integration_role_name
  description        = "Rol usado por la integracion AWS de Datadog."
  assume_role_policy = data.aws_iam_policy_document.datadog_aws_integration_assume_role.json

  tags = {
    Name        = local.datadog_integration_role_name
    Environment = var.datadog_env
    Project     = var.datadog_service_prefix
  }
}

resource "aws_iam_role_policy_attachment" "datadog_aws_integration" {
  count = length(local.datadog_permission_chunks)

  role       = aws_iam_role.datadog_aws_integration.name
  policy_arn = aws_iam_policy.datadog_aws_integration[count.index].arn
}

resource "aws_iam_role_policy_attachment" "datadog_aws_integration_security_audit" {
  role       = aws_iam_role.datadog_aws_integration.name
  policy_arn = "arn:aws:iam::aws:policy/SecurityAudit"
}

resource "datadog_integration_aws_account" "datadog_integration" {
  account_tags = [
    "env:${var.datadog_env}",
    "project:${var.datadog_service_prefix}"
  ]

  aws_account_id = data.aws_caller_identity.current.account_id
  aws_partition  = "aws"

  aws_regions {
    include_all = true
  }

  auth_config {
    aws_auth_config_role {
      role_name = local.datadog_integration_role_name
    }
  }

  resources_config {
    cloud_security_posture_management_collection = false
    extended_collection                          = true
  }

  traces_config {
    xray_services {}
  }

  logs_config {
    lambda_forwarder {}
  }

  metrics_config {
    namespace_filters {}
  }
}

resource "datadog_monitor" "ec2_high_cpu" {
  name    = "[${var.datadog_env}] AWS EC2 CPU alta - ${var.datadog_service_prefix}"
  type    = "metric alert"
  query   = "avg(last_5m):avg:aws.ec2.cpuutilization{${local.datadog_metric_scope}} by {instance_id} > ${var.datadog_cpu_alert_threshold}"
  message = <<EOT
CPU alta detectada en una instancia EC2 del proyecto ${var.datadog_service_prefix}.

Revisar la instancia afectada, validar carga de frontend/backend y confirmar si el trafico es esperado. ${var.datadog_monitor_notify}
EOT

  monitor_thresholds {
    critical = var.datadog_cpu_alert_threshold
    warning  = var.datadog_cpu_warning_threshold
  }

  evaluation_delay = 300
  include_tags     = true
  notify_no_data   = false
  tags             = local.datadog_tags
}
