moved {
  from = aws_wafv2_web_acl.public_albs
  to   = aws_wafv2_web_acl.public_endpoints
}

moved {
  from = aws_wafv2_web_acl_association.public_albs
  to   = aws_wafv2_web_acl_association.regional
}

moved {
  from = aws_cloudwatch_metric_alarm.counted_requests
  to   = aws_cloudwatch_metric_alarm.blocked_requests
}
