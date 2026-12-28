moved {
  from = module.lambda_access["custom_message"].aws_iam_policy.logs
  to   = aws_iam_policy.cognito_logs["custom_message"]
}

moved {
  from = module.lambda_access["custom_message"].aws_iam_role_policy_attachment.logs
  to   = aws_iam_role_policy_attachment.cognito_logs["custom_message"]
}

moved {
  from = module.lambda_access["custom_message"].aws_lambda_permission.trigger
  to   = aws_lambda_permission.cognito["custom_message"]
}

moved {
  from = module.lambda_access["post_confirmation"].aws_iam_policy.logs
  to   = aws_iam_policy.cognito_logs["post_confirmation"]
}

moved {
  from = module.lambda_access["post_confirmation"].aws_iam_role_policy_attachment.logs
  to   = aws_iam_role_policy_attachment.cognito_logs["post_confirmation"]
}

moved {
  from = module.lambda_access["post_confirmation"].aws_iam_policy.ses[0]
  to   = aws_iam_policy.cognito_ses["post_confirmation"]
}

moved {
  from = module.lambda_access["post_confirmation"].aws_iam_role_policy_attachment.ses[0]
  to   = aws_iam_role_policy_attachment.cognito_ses["post_confirmation"]
}

moved {
  from = module.lambda_access["post_confirmation"].aws_lambda_permission.trigger
  to   = aws_lambda_permission.cognito["post_confirmation"]
}

moved {
  from = module.lambda_access["define_auth_challenge"].aws_iam_policy.logs
  to   = aws_iam_policy.cognito_logs["define_auth_challenge"]
}

moved {
  from = module.lambda_access["define_auth_challenge"].aws_iam_role_policy_attachment.logs
  to   = aws_iam_role_policy_attachment.cognito_logs["define_auth_challenge"]
}

moved {
  from = module.lambda_access["define_auth_challenge"].aws_lambda_permission.trigger
  to   = aws_lambda_permission.cognito["define_auth_challenge"]
}

moved {
  from = module.lambda_access["create_auth_challenge"].aws_iam_policy.logs
  to   = aws_iam_policy.cognito_logs["create_auth_challenge"]
}

moved {
  from = module.lambda_access["create_auth_challenge"].aws_iam_role_policy_attachment.logs
  to   = aws_iam_role_policy_attachment.cognito_logs["create_auth_challenge"]
}

moved {
  from = module.lambda_access["create_auth_challenge"].aws_iam_policy.ses[0]
  to   = aws_iam_policy.cognito_ses["create_auth_challenge"]
}

moved {
  from = module.lambda_access["create_auth_challenge"].aws_iam_role_policy_attachment.ses[0]
  to   = aws_iam_role_policy_attachment.cognito_ses["create_auth_challenge"]
}

moved {
  from = module.lambda_access["create_auth_challenge"].aws_lambda_permission.trigger
  to   = aws_lambda_permission.cognito["create_auth_challenge"]
}

moved {
  from = module.lambda_access["verify_auth_challenge"].aws_iam_policy.logs
  to   = aws_iam_policy.cognito_logs["verify_auth_challenge"]
}

moved {
  from = module.lambda_access["verify_auth_challenge"].aws_iam_role_policy_attachment.logs
  to   = aws_iam_role_policy_attachment.cognito_logs["verify_auth_challenge"]
}

moved {
  from = module.lambda_access["verify_auth_challenge"].aws_lambda_permission.trigger
  to   = aws_lambda_permission.cognito["verify_auth_challenge"]
}

moved {
  from = module.lambda_access["pre_sign_up"].aws_iam_policy.logs
  to   = aws_iam_policy.cognito_logs["pre_sign_up"]
}

moved {
  from = module.lambda_access["pre_sign_up"].aws_iam_role_policy_attachment.logs
  to   = aws_iam_role_policy_attachment.cognito_logs["pre_sign_up"]
}

moved {
  from = module.lambda_access["pre_sign_up"].aws_lambda_permission.trigger
  to   = aws_lambda_permission.cognito["pre_sign_up"]
}


moved {
  from = module.cognito_custom_message_function.aws_iam_policy.logs[0]
  to   = aws_iam_policy.cognito_logs["custom_message"]
}

moved {
  from = module.cognito_custom_message_function.aws_iam_role_policy_attachment.logs[0]
  to   = aws_iam_role_policy_attachment.cognito_logs["custom_message"]
}

moved {
  from = module.cognito_custom_message_function.aws_lambda_permission.unqualified_alias_triggers["cognito_devportal"]
  to   = aws_lambda_permission.cognito["custom_message"]
}

moved {
  from = module.cognito_post_confirmation_function.aws_iam_policy.logs[0]
  to   = aws_iam_policy.cognito_logs["post_confirmation"]
}

moved {
  from = module.cognito_post_confirmation_function.aws_iam_role_policy_attachment.logs[0]
  to   = aws_iam_role_policy_attachment.cognito_logs["post_confirmation"]
}

moved {
  from = module.cognito_post_confirmation_function.aws_iam_policy.additional_inline[0]
  to   = aws_iam_policy.cognito_ses["post_confirmation"]
}

moved {
  from = module.cognito_post_confirmation_function.aws_iam_role_policy_attachment.additional_inline[0]
  to   = aws_iam_role_policy_attachment.cognito_ses["post_confirmation"]
}

moved {
  from = module.cognito_post_confirmation_function.aws_lambda_permission.unqualified_alias_triggers["cognito_devportal"]
  to   = aws_lambda_permission.cognito["post_confirmation"]
}

moved {
  from = module.cognito_define_auth_challenge_function.aws_iam_policy.logs[0]
  to   = aws_iam_policy.cognito_logs["define_auth_challenge"]
}

moved {
  from = module.cognito_define_auth_challenge_function.aws_iam_role_policy_attachment.logs[0]
  to   = aws_iam_role_policy_attachment.cognito_logs["define_auth_challenge"]
}

moved {
  from = module.cognito_define_auth_challenge_function.aws_lambda_permission.unqualified_alias_triggers["cognito_devportal"]
  to   = aws_lambda_permission.cognito["define_auth_challenge"]
}

moved {
  from = module.cognito_create_auth_challenge_function.aws_iam_policy.logs[0]
  to   = aws_iam_policy.cognito_logs["create_auth_challenge"]
}

moved {
  from = module.cognito_create_auth_challenge_function.aws_iam_role_policy_attachment.logs[0]
  to   = aws_iam_role_policy_attachment.cognito_logs["create_auth_challenge"]
}

moved {
  from = module.cognito_create_auth_challenge_function.aws_iam_policy.additional_inline[0]
  to   = aws_iam_policy.cognito_ses["create_auth_challenge"]
}

moved {
  from = module.cognito_create_auth_challenge_function.aws_iam_role_policy_attachment.additional_inline[0]
  to   = aws_iam_role_policy_attachment.cognito_ses["create_auth_challenge"]
}

moved {
  from = module.cognito_create_auth_challenge_function.aws_lambda_permission.unqualified_alias_triggers["cognito_devportal"]
  to   = aws_lambda_permission.cognito["create_auth_challenge"]
}

moved {
  from = module.cognito_verify_auth_challenge_function.aws_iam_policy.logs[0]
  to   = aws_iam_policy.cognito_logs["verify_auth_challenge"]
}

moved {
  from = module.cognito_verify_auth_challenge_function.aws_iam_role_policy_attachment.logs[0]
  to   = aws_iam_role_policy_attachment.cognito_logs["verify_auth_challenge"]
}

moved {
  from = module.cognito_verify_auth_challenge_function.aws_lambda_permission.unqualified_alias_triggers["cognito_devportal"]
  to   = aws_lambda_permission.cognito["verify_auth_challenge"]
}

moved {
  from = module.cognito_pre_sign_up_function[0].aws_iam_policy.logs[0]
  to   = aws_iam_policy.cognito_logs["pre_sign_up"]
}

moved {
  from = module.cognito_pre_sign_up_function[0].aws_iam_role_policy_attachment.logs[0]
  to   = aws_iam_role_policy_attachment.cognito_logs["pre_sign_up"]
}

moved {
  from = module.cognito_pre_sign_up_function[0].aws_lambda_permission.unqualified_alias_triggers["cognito_devportal"]
  to   = aws_lambda_permission.cognito["pre_sign_up"]
}
