moved {
  from = module.lambda_access["sync"].aws_iam_policy.logs
  to   = aws_iam_policy.active_campaign_logs["sync"]
}

moved {
  from = module.lambda_access["sync"].aws_iam_role_policy_attachment.logs
  to   = aws_iam_role_policy_attachment.active_campaign_logs["sync"]
}

moved {
  from = module.lambda_access["sync"].aws_lambda_permission.trigger
  to   = aws_lambda_permission.active_campaign["sync"]
}

moved {
  from = module.lambda_access["resync"].aws_iam_policy.logs
  to   = aws_iam_policy.active_campaign_logs["resync"]
}

moved {
  from = module.lambda_access["resync"].aws_iam_role_policy_attachment.logs
  to   = aws_iam_role_policy_attachment.active_campaign_logs["resync"]
}

moved {
  from = module.lambda_access["resync"].aws_lambda_permission.trigger
  to   = aws_lambda_permission.active_campaign["resync"]
}
