locals {
  clickhouse_db   = "default"
  clickhouse_user = "clickhouse"
}

resource "aws_ecs_cluster" "langfuse" {
  name = local.prefix

  setting {
    name  = "containerInsights"
    value = "enabled"
  }

  configuration {
    execute_command_configuration {
      logging = "OVERRIDE"

      log_configuration {
        cloud_watch_log_group_name = aws_cloudwatch_log_group.langfuse_worker.name
        s3_key_prefix              = "/aws/ecs/langfuse/logs"
      }
    }
  }

  service_connect_defaults {
    namespace = aws_service_discovery_private_dns_namespace.langfuse.arn
  }
  tags = {
    Name = "langfuse"
  }
}

# resource "aws_ecs_cluster_capacity_providers" "langfuse" {
#   cluster_name       = aws_ecs_cluster.langfuse.name
#   capacity_providers = [var.is_spot_instance ? "FARGATE_SPOT" : "FARGATE"]
#   default_capacity_provider_strategy {
#     capacity_provider = var.is_spot_instance ? "FARGATE_SPOT" : "FARGATE"
#   }
# }

resource "aws_ecs_task_definition" "clickhouse" {
  family                   = "langfuse-clickhouse"
  cpu                      = 2048
  memory                   = 4096
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]

  execution_role_arn = aws_iam_role.langfuse_ecs_task_execute_role.arn
  task_role_arn      = aws_iam_role.langfuse_task_role.arn

  volume {
    name = "langfuse-clickhouse_data"

    efs_volume_configuration {
      file_system_id = aws_efs_file_system.clickhouse_data.id
      root_directory = "/"
    }
  }

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "ARM64"
  }

  container_definitions = jsonencode([
    {
      name      = "clickhouse"
      image     = "${aws_ecr_repository.repositories["clickhouse"].repository_url}:25.8.8.26-alpine"
      cpu       = 2048
      memory    = 4096
      essential = true

      ulimits = [
        {
          name      = "nofile"
          softLimit = 65535
          hardLimit = 65535
        }
      ]

      portMappings = [
        {
          // ClickHouse HTTP interface
          containerPort = 8123
          hostPort      = 8123
          protocol      = "tcp"
        },
        {
          // ClickHouse native interface
          containerPort = 9000
          hostPort      = 9000
          protocol      = "tcp"
        }
      ]

      environment = [
        {
          name  = "CLICKHOUSE_DB"
          value = local.clickhouse_db
        },
        {
          name  = "CLICKHOUSE_USER"
          value = local.clickhouse_user
        },
        {
          name  = "AWS_REGION"
          value = var.region
        },
        # {
        #   name = "S3_BUCKET"
        #   value = aws_s3_bucket.langfuse_clickhouse.id
        # }
      ]

      secrets = [
        {
          name      = "CLICKHOUSE_PASSWORD"
          valueFrom = aws_secretsmanager_secret.clickhouse_password.arn
        }
      ]

      healthCheck = {
        command     = ["CMD-SHELL", "wget --no-verbose --tries=1 --spider http://localhost:8123/ping || exit 1"]
        interval    = 5
        timeout     = 5
        retries     = 10
        startPeriod = 1
      }

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-stream-prefix = "langfuse-clickhouse"
          awslogs-region        = var.region
          awslogs-group         = aws_cloudwatch_log_group.clickhouse.name
          mode                  = "non-blocking",
        }
      }

      mountPoints = [
        {
          sourceVolume  = "langfuse-clickhouse_data"
          containerPath = "/var/lib/clickhouse"
          readOnly      = false
        },
      ]
    }
  ])
}

resource "aws_ecs_task_definition" "langfuse_worker" {
  family                   = "langfuse-worker"
  cpu                      = 2048
  memory                   = 4096
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]

  execution_role_arn = aws_iam_role.langfuse_ecs_task_execute_role.arn
  task_role_arn      = aws_iam_role.langfuse_task_role.arn

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "ARM64"
  }

  container_definitions = jsonencode([
    {
      name      = "worker"
      image     = "${aws_ecr_repository.repositories["langfuse-worker"].repository_url}:3.115"
      cpu       = 2048
      memory    = 4096
      essential = true
      linuxParameters = {
        initProcessEnabled = true
      }
      portMappings = [{ containerPort : 3030 }]
      environment = [
        {
          name  = "TELEMETRY_ENABLED"
          value = "true"
        },
        {
          name  = "LANGFUSE_ENABLE_EXPERIMENTAL_FEATURES"
          value = "true"
        },
        {
          name  = "CLICKHOUSE_MIGRATION_URL"
          value = "clickhouse://${aws_service_discovery_service.clickhouse.name}.${aws_service_discovery_private_dns_namespace.langfuse.name}:9000"
        },
        {
          name  = "CLICKHOUSE_URL"
          value = "http://${aws_service_discovery_service.clickhouse.name}.${aws_service_discovery_private_dns_namespace.langfuse.name}:8123"
        },
        {
          name  = "CLICKHOUSE_USER"
          value = local.clickhouse_user
        },
        {
          name  = "CLICKHOUSE_CLUSTER_ENABLED"
          value = "false"
        },
        {
          name  = "LANGFUSE_S3_BATCH_EXPORT_ENABLED"
          value = "true"
        },
        {
          name  = "LANGFUSE_S3_BATCH_EXPORT_BUCKET"
          value = aws_s3_bucket.langfuse_event.id
        },
        {
          name  = "LANGFUSE_S3_BATCH_EXPORT_PREFIX"
          value = "batch-exports/"
        },
        {
          name  = "LANGFUSE_S3_EVENT_UPLOAD_BUCKET"
          value = aws_s3_bucket.langfuse_event.id
        },
        {
          name  = "LANGFUSE_S3_EVENT_UPLOAD_REGION"
          value = var.region
        },
        {
          name  = "LANGFUSE_S3_EVENT_UPLOAD_PREFIX"
          value = "events/"
        },
        {
          name  = "LANGFUSE_S3_MEDIA_UPLOAD_BUCKET"
          value = aws_s3_bucket.langfuse_blob.id
        },
        {
          name  = "LANGFUSE_S3_MEDIA_UPLOAD_ENABLED"
          value = "true"
        },
        {
          name  = "REDIS_HOST"
          value = aws_elasticache_replication_group.langfuse_cache.primary_endpoint_address
        },
        {
          name  = "REDIS_PORT"
          value = "6379"
        },
        {
          name  = "REDIS_TLS_ENABLED"
          value = "true"
        },
        {
          name  = "REDIS_AUTH"
          value = aws_elasticache_replication_group.langfuse_cache.auth_token
        },
        {
          name  = "NODE_OPTIONS"
          value = "--max-old-space-size=4096"
        },
        {
          name  = "LANGFUSE_ENABLE_BACKGROUND_MIGRATIONS",
          value = "false"
        }
      ]
      secrets = [
        {
          name      = "DATABASE_URL"
          valueFrom = aws_secretsmanager_secret.langfuse_database_url.arn
        },
        {
          name      = "CLICKHOUSE_PASSWORD"
          valueFrom = aws_secretsmanager_secret.clickhouse_password.arn
        },
        {
          name      = "SALT"
          valueFrom = module.salt.ssm_parameter_arn
        },
        {
          name      = "ENCRYPTION_KEY"
          valueFrom = module.encryption_key.ssm_parameter_arn
        },
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-stream-prefix = "langfuse-worker"
          awslogs-region        = var.region
          awslogs-group         = aws_cloudwatch_log_group.langfuse_worker.name
        }
      }

    },
  ])
}

resource "aws_ecs_task_definition" "langfuse_web" {
  family                   = "langfuse-web"
  cpu                      = 512
  memory                   = 1024
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]

  execution_role_arn = aws_iam_role.langfuse_ecs_task_execute_role.arn
  task_role_arn      = aws_iam_role.langfuse_task_role.arn

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "X86_64"
  }

  container_definitions = jsonencode([
    {
      name      = "web"
      image     = "${aws_ecr_repository.repositories["langfuse-web"].repository_url}:3.115"
      cpu       = 512
      memory    = 1024
      essential = true
      linuxParameters = {
        initProcessEnabled = true
      }
      portMappings = [{ containerPort : 3000 }]
      environment = [
        {
          name  = "NEXTAUTH_URL"
          value = "https://${var.custom_domain_name}"
        },
        {
          name  = "HOSTNAME"
          value = "0.0.0.0"
        },
        {
          name  = "S3_BUCKET_NAME"
          value = aws_s3_bucket.langfuse_blob.id
        },
        {
          name  = "LANGFUSE_S3_MEDIA_UPLOAD_ENABLED"
          value = "true"
        },
        {
          name  = "LANGFUSE_S3_MEDIA_UPLOAD_BUCKET"
          value = aws_s3_bucket.langfuse_blob.id
        },
        {
          name  = "LANGFUSE_S3_MEDIA_DOWNLOAD_URL_EXPIRY_SECONDS"
          value = "604800" # 1 week
        },

        {
          name  = "CLICKHOUSE_MIGRATION_URL"
          value = "clickhouse://${aws_service_discovery_service.clickhouse.name}.${aws_service_discovery_private_dns_namespace.langfuse.name}:9000"
        },
        {
          name  = "CLICKHOUSE_URL"
          value = "http://${aws_service_discovery_service.clickhouse.name}.${aws_service_discovery_private_dns_namespace.langfuse.name}:8123"
        },
        {
          name  = "CLICKHOUSE_USER"
          value = local.clickhouse_user
        },
        {
          name  = "CLICKHOUSE_CLUSTER_ENABLED"
          value = "false"
        },

        {
          name  = "LANGFUSE_S3_EVENT_UPLOAD_BUCKET"
          value = aws_s3_bucket.langfuse_event.id
        },
        {
          name  = "LANGFUSE_S3_EVENT_UPLOAD_REGION"
          value = var.region
        },
        {
          name  = "LANGFUSE_S3_EVENT_UPLOAD_PREFIX"
          value = "events/"
        },

        {
          name  = "REDIS_AUTH"
          value = aws_elasticache_replication_group.langfuse_cache.auth_token
        },
        {
          name  = "REDIS_HOST"
          value = aws_elasticache_replication_group.langfuse_cache.primary_endpoint_address
        },
        {
          name  = "REDIS_PORT"
          value = "6379"
        },
        {
          name  = "REDIS_TLS_ENABLED"
          value = "true"
        },

        {
          name  = "TELEMETRY_ENABLED"
          value = "true"
        },
        {
          name  = "LANGFUSE_ENABLE_EXPERIMENTAL_FEATURES"
          value = "true"
        },
        {
          name  = "LANGFUSE_SDK_CI_SYNC_PROCESSING_ENABLED"
          value = "false"
        },
        {
          name  = "LANGFUSE_READ_FROM_POSTGRES_ONLY"
          value = "false"
        },
        {
          name  = "LANGFUSE_READ_FROM_CLICKHOUSE_ONLY"
          value = "true"
        },
        {
          name  = "LANGFUSE_RETURN_FROM_CLICKHOUSE"
          value = "true"
        },
        {
          name  = "AUTH_COGNITO_ALLOW_ACCOUNT_LINKING",
          value = "true"
        },
        {
          name  = "LANGFUSE_INIT_ORG_ID",
          value = "pagopa"
        },
        {
          name  = "LANGFUSE_INIT_ORG_NAME",
          value = "PagoPA"
        },
        {
          name  = "AUTH_DISABLE_USERNAME_PASSWORD",
          value = "true"
        },
        {
          name  = "AUTH_DISABLE_SIGNUP",
          value = "false"
        },
        {
          name  = "LANGFUSE_INIT_USER_EMAIL",
          value = local.langfuse_master_email
        },
        {
          name  = "LANGFUSE_INIT_USER_NAME",
          value = local.langfuse_master_user_name
        },
        {
          name  = "LANGFUSE_ENABLE_BACKGROUND_MIGRATIONS",
          value = "false"
        }
      ]
      secrets = [
        {
          name      = "DATABASE_URL"
          valueFrom = aws_secretsmanager_secret.langfuse_database_url.arn
        },
        {
          name      = "CLICKHOUSE_PASSWORD"
          valueFrom = aws_secretsmanager_secret.clickhouse_password.arn
        },
        {
          name      = "NEXTAUTH_SECRET"
          valueFrom = module.nextauth_secret.ssm_parameter_arn
        },
        {
          name      = "SALT"
          valueFrom = module.salt.ssm_parameter_arn
        },
        {
          name      = "ENCRYPTION_KEY"
          valueFrom = module.encryption_key.ssm_parameter_arn
        },
        {
          name      = "AUTH_COGNITO_CLIENT_ID",
          valueFrom = local.user_pool_client_id_param_arn
        },
        {
          name      = "AUTH_COGNITO_CLIENT_SECRET",
          valueFrom = local.user_pool_client_secret_param_arn
        },
        {
          name      = "AUTH_COGNITO_ISSUER",
          valueFrom = local.user_pool_issuer_param_arn
        },
        {
          name      = "LANGFUSE_INIT_USER_PASSWORD",
          valueFrom = local.master_user_password_param_arn
        },
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-stream-prefix = "langfuse-web"
          awslogs-region        = var.region
          awslogs-group         = aws_cloudwatch_log_group.langfuse_web.name
        }
      }

    },
  ])
}

resource "aws_ecs_service" "langfuse_worker" {
  name            = "langfuse_worker"
  cluster         = aws_ecs_cluster.langfuse.arn
  task_definition = aws_ecs_task_definition.langfuse_worker.arn
  desired_count   = var.worker_desire_count
  launch_type     = "FARGATE"

  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  network_configuration {
    security_groups = [aws_security_group.langfuse_worker.id]
    subnets         = var.private_subnet_ids
  }
  tags = {
    Name = "langfuse_worker"
  }

  service_connect_configuration {
    enabled = true
  }
}

resource "aws_ecs_service" "langfuse_web" {
  name            = "langfuse_web"
  cluster         = aws_ecs_cluster.langfuse.arn
  task_definition = aws_ecs_task_definition.langfuse_web.arn
  desired_count   = var.web_desire_count
  launch_type     = "FARGATE"

  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  network_configuration {
    security_groups = [aws_security_group.langfuse_web.id]
    subnets         = var.private_subnet_ids
  }
  tags = {
    Name = "langfuse_web"
  }

  service_registries {
    registry_arn = aws_service_discovery_service.langfuse-web.arn
  }

  service_connect_configuration {
    enabled = true
  }

  load_balancer {
    target_group_arn = module.langfuse_load_balancer.target_groups["web-target-group"].arn
    container_name   = "web"
    container_port   = 3000
  }
}

resource "aws_ecs_service" "clickhouse" {
  name            = "clickhouse"
  cluster         = aws_ecs_cluster.langfuse.arn
  task_definition = aws_ecs_task_definition.clickhouse.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  deployment_maximum_percent         = 100
  deployment_minimum_healthy_percent = 0
  availability_zone_rebalancing      = "DISABLED"

  deployment_circuit_breaker {
    enable   = true
    rollback = false
  }

  network_configuration {
    security_groups = [aws_security_group.clickhouse.id]
    subnets         = var.private_subnet_ids
  }

  service_registries {
    registry_arn = aws_service_discovery_service.clickhouse.arn
  }

  tags = {
    Name = "langfuse_clickhouse"
  }
}
