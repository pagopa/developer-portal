moved {
  from = module.lambda_sync.aws_iam_policy.logs[0]
  to   = module.lambda_access["sync"].aws_iam_policy.logs
}

moved {
  from = module.lambda_sync.aws_iam_role_policy_attachment.logs[0]
  to   = module.lambda_access["sync"].aws_iam_role_policy_attachment.logs
}

moved {
  from = module.lambda_sync.aws_lambda_permission.unqualified_alias_triggers["sqs"]
  to   = module.lambda_access["sync"].aws_lambda_permission.trigger
}

moved {
  from = module.lambda_resync.aws_iam_policy.logs[0]
  to   = module.lambda_access["resync"].aws_iam_policy.logs
}

moved {
  from = module.lambda_resync.aws_iam_role_policy_attachment.logs[0]
  to   = module.lambda_access["resync"].aws_iam_role_policy_attachment.logs
}

moved {
  from = module.lambda_resync.aws_lambda_permission.unqualified_alias_triggers["sqs"]
  to   = module.lambda_access["resync"].aws_lambda_permission.trigger
}
