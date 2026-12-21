moved {
  from = module.video_waf
  to   = module.video_waf[0]
}

module "video_waf" {
  count  = var.enable_waf ? 1 : 0
  source = "../waf"

  providers = {
    aws = aws.us-east-1
  }

  environment              = var.environment
  name                     = "${var.project_name}-video-waf"
  metric_name_prefix       = "devportal-${var.environment}-alb" # Retain existing rule metric names.
  scope                    = "CLOUDFRONT"
  sampled_requests_enabled = false
}
