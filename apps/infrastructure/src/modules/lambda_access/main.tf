# Preserve the managed policies and stable statement IDs used before Lambda module v7.
variable "function" {
  type = object({
    lambda_function_name            = string
    lambda_role_name                = string
    lambda_cloudwatch_log_group_arn = string
  })
}

variable "trigger" {
  type = object({
    statement_id = string
    principal    = string
    source_arn   = string
  })
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "ses" {
  type    = object({ domain_identity_arn = string })
  default = null
}

resource "aws_lambda_permission" "trigger" {
  function_name = var.function.lambda_function_name
  statement_id  = var.trigger.statement_id
  action        = "lambda:InvokeFunction"
  principal     = var.trigger.principal
  source_arn    = var.trigger.source_arn
}

resource "aws_iam_policy" "logs" {
  name = "${var.function.lambda_role_name}-logs"
  tags = var.tags
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"]
      Resource = [
        "${var.function.lambda_cloudwatch_log_group_arn}:*",
        "${var.function.lambda_cloudwatch_log_group_arn}:*:*"
      ]
    }]
  })
}

resource "aws_iam_role_policy_attachment" "logs" {
  role       = var.function.lambda_role_name
  policy_arn = aws_iam_policy.logs.arn
}

resource "aws_iam_policy" "ses" {
  count = var.ses == null ? 0 : 1

  name = "${var.function.lambda_role_name}-inline"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "ses"
      Effect   = "Allow"
      Action   = ["ses:SendEmail", "ses:SendRawEmail"]
      Resource = var.ses.domain_identity_arn
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ses" {
  count = length(aws_iam_policy.ses)

  role       = var.function.lambda_role_name
  policy_arn = aws_iam_policy.ses[0].arn
}
