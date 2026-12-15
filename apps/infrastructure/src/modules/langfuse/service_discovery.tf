resource "aws_service_discovery_private_dns_namespace" "langfuse" {
  name        = "langfuse.local"
  description = "Langfuse Service Discovery namespace"
  vpc         = var.vpc_id
}

resource "aws_service_discovery_service" "clickhouse" {
  name = "${local.prefix}-clickhouse"

  dns_config {
    namespace_id = aws_service_discovery_private_dns_namespace.langfuse.id

    dns_records {
      ttl  = 10
      type = "A"
    }
  }

  health_check_custom_config {}

  lifecycle {
    # AWS fixes this value at 1; removing it from state would replace the service.
    ignore_changes = [health_check_custom_config[0].failure_threshold]
  }
}

resource "aws_service_discovery_service" "langfuse-web" {
  name = "${local.prefix}-langfuse-web"

  dns_config {
    namespace_id = aws_service_discovery_private_dns_namespace.langfuse.id

    dns_records {
      ttl  = 10
      type = "A"
    }
  }

  health_check_custom_config {}

  lifecycle {
    # AWS fixes this value at 1; removing it from state would replace the service.
    ignore_changes = [health_check_custom_config[0].failure_threshold]
  }
}
