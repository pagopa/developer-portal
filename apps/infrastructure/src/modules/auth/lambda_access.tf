locals {
  cognito_lambda_access = merge({
    custom_message = {
      function_name = module.cognito_custom_message_function.lambda_function_name
      role_name     = module.cognito_custom_message_function.lambda_role_name
      log_group_arn = module.cognito_custom_message_function.lambda_cloudwatch_log_group_arn
      ses           = false
    }
    post_confirmation = {
      function_name = module.cognito_post_confirmation_function.lambda_function_name
      role_name     = module.cognito_post_confirmation_function.lambda_role_name
      log_group_arn = module.cognito_post_confirmation_function.lambda_cloudwatch_log_group_arn
      ses           = true
    }
    define_auth_challenge = {
      function_name = module.cognito_define_auth_challenge_function.lambda_function_name
      role_name     = module.cognito_define_auth_challenge_function.lambda_role_name
      log_group_arn = module.cognito_define_auth_challenge_function.lambda_cloudwatch_log_group_arn
      ses           = false
    }
    create_auth_challenge = {
      function_name = module.cognito_create_auth_challenge_function.lambda_function_name
      role_name     = module.cognito_create_auth_challenge_function.lambda_role_name
      log_group_arn = module.cognito_create_auth_challenge_function.lambda_cloudwatch_log_group_arn
      ses           = true
    }
    verify_auth_challenge = {
      function_name = module.cognito_verify_auth_challenge_function.lambda_function_name
      role_name     = module.cognito_verify_auth_challenge_function.lambda_role_name
      log_group_arn = module.cognito_verify_auth_challenge_function.lambda_cloudwatch_log_group_arn
      ses           = false
    }
    }, length(module.cognito_pre_sign_up_function) > 0 ? {
    pre_sign_up = {
      function_name = module.cognito_pre_sign_up_function[0].lambda_function_name
      role_name     = module.cognito_pre_sign_up_function[0].lambda_role_name
      log_group_arn = module.cognito_pre_sign_up_function[0].lambda_cloudwatch_log_group_arn
      ses           = false
    }
  } : {})
}

resource "aws_lambda_permission" "cognito" {
  for_each = local.cognito_lambda_access

  function_name = each.value.function_name
  statement_id  = "cognito_devportal"
  action        = "lambda:InvokeFunction"
  principal     = "cognito-idp.amazonaws.com"
  source_arn    = aws_cognito_user_pool.devportal.arn
}

resource "aws_iam_policy" "cognito_logs" {
  for_each = local.cognito_lambda_access

  name = "${each.value.role_name}-logs"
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

resource "aws_iam_role_policy_attachment" "cognito_logs" {
  for_each = local.cognito_lambda_access

  role       = each.value.role_name
  policy_arn = aws_iam_policy.cognito_logs[each.key].arn
}

resource "aws_iam_policy" "cognito_ses" {
  for_each = {
    for name, config in local.cognito_lambda_access : name => config
    if config.ses
  }

  name = "${each.value.role_name}-inline"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "ses"
      Effect   = "Allow"
      Action   = ["ses:SendEmail", "ses:SendRawEmail"]
      Resource = var.ses_domain_identity_arn
    }]
  })
}

resource "aws_iam_role_policy_attachment" "cognito_ses" {
  for_each = aws_iam_policy.cognito_ses

  role       = local.cognito_lambda_access[each.key].role_name
  policy_arn = each.value.arn
}
