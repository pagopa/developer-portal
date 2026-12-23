# Lambda Function for SQS FIFO
module "lambda_resync" {
  source = "git::github.com/terraform-aws-modules/terraform-aws-lambda.git?ref=a3aef1392880f02f6b52bbd553c4d12f565541db" # v8.13.4

  function_name = "${local.prefix}-resync-lambda"
  description   = "Lambda function that resyncs Active Campaign failed events"

  environment_variables = {
    AC_API_KEY_PARAM           = module.active_campaign_api_key.ssm_parameter_name
    AC_BASE_URL_PARAM          = module.active_campaign_base_url.ssm_parameter_name
    COGNITO_USER_POOL_ID       = var.cognito_user_pool.id
    DYNAMO_WEBINARS_TABLE_NAME = var.webinar_subscriptions_ddb.name
    # Custom field id
    AC_CONTACT_JOB_ROLE_FIELD_ID     = "1"
    AC_COMPANY_TYPE_FIELD_ID         = "2"
    AC_MAILINGLIST_ACCEPTED_FIELD_ID = var.environment == "dev" ? "4" : "3"
    AC_SURVEY_ACCEPTED_FIELD_ID      = var.environment == "dev" ? "5" : "4"
    AC_PREFERRED_LANGUAGE_FIELD_ID   = var.environment == "dev" ? "6" : "5"
  }

  runtime       = "nodejs22.x"
  architectures = ["x86_64"]

  # Application code is deployed separately; this repository manages configuration only.
  handler                       = "index.resyncQueue"
  create_package                = false
  local_existing_package        = "builds/ffdd3c52e6ac83891948492cb2ed612efce6dd24e497d37a6bebb2ce9511a3cb.zip"
  ignore_source_code_hash       = true
  attach_cloudwatch_logs_policy = false

  timeout                = 120
  memory_size            = 256
  maximum_retry_attempts = 3

  event_source_mapping = {
    sqs = {
      event_source_arn = aws_sqs_queue.fifo_dlq_queue.arn
      batch_size       = 1
      scaling_config = {
        maximum_concurrency = 2
      }
    }
  }

  tags = var.tags
}
