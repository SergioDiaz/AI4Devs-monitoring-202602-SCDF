resource "datadog_dashboard" "ec2_dashboard" {
  title       = "AWS EC2 Monitoring - ${var.datadog_service_prefix}"
  description = "Metricas clave de EC2, red y agente Datadog para el proyecto ${var.datadog_service_prefix}."
  layout_type = "ordered"

  widget {
    timeseries_definition {
      title = "EC2 CPU utilization"

      request {
        q = "avg:aws.ec2.cpuutilization{project:${var.datadog_service_prefix},env:${var.datadog_env}} by {instance_id}"
      }
    }
  }

  widget {
    timeseries_definition {
      title = "EC2 network in"

      request {
        q = "avg:aws.ec2.network_in{project:${var.datadog_service_prefix},env:${var.datadog_env}} by {instance_id}"
      }
    }
  }

  widget {
    timeseries_definition {
      title = "EC2 network out"

      request {
        q = "avg:aws.ec2.network_out{project:${var.datadog_service_prefix},env:${var.datadog_env}} by {instance_id}"
      }
    }
  }

  widget {
    timeseries_definition {
      title = "EC2 EBS read/write bytes"

      request {
        q = "avg:aws.ec2.ebs_read_bytes{project:${var.datadog_service_prefix},env:${var.datadog_env}} by {instance_id}"
      }

      request {
        q = "avg:aws.ec2.ebs_write_bytes{project:${var.datadog_service_prefix},env:${var.datadog_env}} by {instance_id}"
      }
    }
  }

  widget {
    timeseries_definition {
      title = "Agent CPU by host"

      request {
        q = "avg:system.cpu.user{project:${var.datadog_service_prefix},env:${var.datadog_env}} by {host}"
      }
    }
  }

  widget {
    timeseries_definition {
      title = "Agent memory used by host"

      request {
        q = "avg:system.mem.used{project:${var.datadog_service_prefix},env:${var.datadog_env}} by {host}"
      }
    }
  }
}
