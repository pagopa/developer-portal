## API Gateway for webinar metrics — eu-south-1 ##

resource "aws_api_gateway_rest_api" "webinar_metrics" {
  provider    = aws.eu-south-1
  name        = "${var.project_name}-webinar-metrics-api"
  description = "REST API for webinar metrics"

  # External clients still invoke this API through the default execute-api
  # endpoint, so keep it enabled but reject TLS 1.0/1.1 connections.
  # AWS does not allow changing an existing API from the legacy TLS_1_0 policy
  # to the legacy TLS_1_2 policy, so use the enhanced TLS 1.2 + 1.3 policy.
  security_policy      = "SecurityPolicy_TLS13_1_2_2021_06"
  endpoint_access_mode = "BASIC"

  endpoint_configuration {
    types = ["REGIONAL"]
  }
}

resource "aws_api_gateway_resource" "metrics" {
  provider    = aws.eu-south-1
  rest_api_id = aws_api_gateway_rest_api.webinar_metrics.id
  parent_id   = aws_api_gateway_rest_api.webinar_metrics.root_resource_id
  path_part   = "metrics"
}

resource "aws_api_gateway_method" "metrics_post" {
  provider         = aws.eu-south-1
  rest_api_id      = aws_api_gateway_rest_api.webinar_metrics.id
  resource_id      = aws_api_gateway_resource.metrics.id
  http_method      = "POST"
  authorization    = "NONE"
  api_key_required = true
}

resource "aws_api_gateway_integration" "metrics_lambda" {
  provider                = aws.eu-south-1
  rest_api_id             = aws_api_gateway_rest_api.webinar_metrics.id
  resource_id             = aws_api_gateway_resource.metrics.id
  http_method             = aws_api_gateway_method.metrics_post.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.webinar_metrics.invoke_arn
}

resource "aws_api_gateway_deployment" "webinar_metrics" {
  provider    = aws.eu-south-1
  rest_api_id = aws_api_gateway_rest_api.webinar_metrics.id

  depends_on = [
    aws_api_gateway_resource.metrics,
    aws_api_gateway_method.metrics_post,
    aws_api_gateway_integration.metrics_lambda,
  ]

  triggers = {
    redeployment = sha1(jsonencode({
      endpoint_types = aws_api_gateway_rest_api.webinar_metrics.endpoint_configuration[0].types
      resource = {
        id        = aws_api_gateway_resource.metrics.id
        parent_id = aws_api_gateway_resource.metrics.parent_id
        path_part = aws_api_gateway_resource.metrics.path_part
      }
      method = {
        http_method      = aws_api_gateway_method.metrics_post.http_method
        authorization    = aws_api_gateway_method.metrics_post.authorization
        api_key_required = aws_api_gateway_method.metrics_post.api_key_required
      }
      integration = {
        http_method             = aws_api_gateway_integration.metrics_lambda.http_method
        integration_http_method = aws_api_gateway_integration.metrics_lambda.integration_http_method
        type                    = aws_api_gateway_integration.metrics_lambda.type
        uri                     = aws_api_gateway_integration.metrics_lambda.uri
      }
    }))
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_api_gateway_stage" "webinar_metrics" {
  provider      = aws.eu-south-1
  deployment_id = aws_api_gateway_deployment.webinar_metrics.id
  rest_api_id   = aws_api_gateway_rest_api.webinar_metrics.id
  stage_name    = var.webinar_metrics_stage_name
}

resource "aws_api_gateway_api_key" "webinar_metrics" {
  provider = aws.eu-south-1
  name     = "${var.project_name}-webinar-metrics-key"
  enabled  = true
}

resource "aws_api_gateway_usage_plan" "webinar_metrics" {
  provider = aws.eu-south-1
  name     = "${var.project_name}-webinar-metrics-plan"

  api_stages {
    api_id = aws_api_gateway_rest_api.webinar_metrics.id
    stage  = aws_api_gateway_stage.webinar_metrics.stage_name
  }

  throttle_settings {
    rate_limit  = 2
    burst_limit = 2
  }

  quota_settings {
    limit  = 100
    period = "DAY"
  }
}

resource "aws_api_gateway_usage_plan_key" "webinar_metrics" {
  provider      = aws.eu-south-1
  key_id        = aws_api_gateway_api_key.webinar_metrics.id
  key_type      = "API_KEY"
  usage_plan_id = aws_api_gateway_usage_plan.webinar_metrics.id
}

resource "aws_lambda_permission" "apigw_webinar_metrics" {
  provider      = aws.eu-south-1
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.webinar_metrics.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.webinar_metrics.execution_arn}/*/*"
}
