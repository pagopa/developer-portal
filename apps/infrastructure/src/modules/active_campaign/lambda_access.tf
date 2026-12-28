locals {
  active_campaign_lambda_triggers = {
    sync = {
      function_name = module.lambda_sync.lambda_function_name
      role_name     = module.lambda_sync.lambda_role_name
      log_group_arn = module.lambda_sync.lambda_cloudwatch_log_group_arn
      source_arn    = aws_sqs_queue.fifo_queue.arn
    }
    resync = {
      function_name = module.lambda_resync.lambda_function_name
      role_name     = module.lambda_resync.lambda_role_name
      log_group_arn = module.lambda_resync.lambda_cloudwatch_log_group_arn
      source_arn    = aws_sqs_queue.fifo_dlq_queue.arn
    }
  }
}

resource "aws_lambda_permission" "active_campaign" {
  for_each = local.active_campaign_lambda_triggers

  function_name = each.value.function_name
  statement_id  = "sqs"
  action        = "lambda:InvokeFunction"
  principal     = "sqs.amazonaws.com"
  source_arn    = each.value.source_arn
}

resource "aws_iam_policy" "active_campaign_logs" {
  for_each = local.active_campaign_lambda_triggers

  name = "${each.value.role_name}-logs"
  tags = var.tags
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"]
      Resource = [
        "${each.value.log_group_arn}:*",
        "${each.value.log_group_arn}:*:*"
      ]
    }]
  })
}

resource "aws_iam_role_policy_attachment" "active_campaign_logs" {
  for_each = local.active_campaign_lambda_triggers

  role       = each.value.role_name
  policy_arn = aws_iam_policy.active_campaign_logs[each.key].arn
}
