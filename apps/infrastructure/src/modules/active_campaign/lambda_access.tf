module "lambda_access" {
  source = "../lambda_access"
  for_each = {
    sync   = { function = module.lambda_sync, queue_arn = aws_sqs_queue.fifo_queue.arn }
    resync = { function = module.lambda_resync, queue_arn = aws_sqs_queue.fifo_dlq_queue.arn }
  }

  function = each.value.function
  tags     = var.tags
  trigger = {
    statement_id = "sqs"
    principal    = "sqs.amazonaws.com"
    source_arn   = each.value.queue_arn
  }
}
