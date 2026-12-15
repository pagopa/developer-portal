module "lambda_access" {
  source = "../lambda_access"
  for_each = merge({
    custom_message        = module.cognito_custom_message_function
    post_confirmation     = module.cognito_post_confirmation_function
    define_auth_challenge = module.cognito_define_auth_challenge_function
    create_auth_challenge = module.cognito_create_auth_challenge_function
    verify_auth_challenge = module.cognito_verify_auth_challenge_function
  }, { for fn in module.cognito_pre_sign_up_function : "pre_sign_up" => fn })

  function = each.value
  trigger = {
    statement_id = "cognito_devportal"
    principal    = "cognito-idp.amazonaws.com"
    source_arn   = aws_cognito_user_pool.devportal.arn
  }
  ses = contains(["post_confirmation", "create_auth_challenge"], each.key) ? {
    domain_identity_arn = var.ses_domain_identity_arn
  } : null
}
