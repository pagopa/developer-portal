variable "aws_region" {
  description = "The AWS region to deploy resources in."
  type        = string
  default     = "eu-central-1"
}

variable "project_name" {
  description = "A name for the project to prefix resources."
  type        = string
}

variable "ivs_channels" {
  description = "A map of IVS channels to create. The key will be used for resource identification."
  type = map(object({
    name         = string
    latency_mode = optional(string, "LOW")
    type         = optional(string, "STANDARD")
  }))
  default = {}
}

variable "custom_domain_name" {
  description = "The custom domain name (e.g., video.example.com) to assign to the CloudFront distribution."
  type        = string
  default     = null
}

variable "route53_zone_id" {
  description = "The ID of the existing Route 53 hosted zone for the custom domain."
  type        = string
  default     = null
}

variable "environment" {
  type        = string
  description = "Environment"
}

variable "alerting_email" {
  type        = string
  description = "Email address used for SNS alarm subscriptions"
}

variable "strapi_api_url" {
  description = "The URL of the Strapi API."
  type        = string
}



variable "webinar_metrics_stage_name" {
  description = "The api webinar metrics stage name."
  type        = string
  default     = "v1"
}

variable "github_repository" {
  description = "The GitHub repository (e.g., org/repo) allowed to assume the deploy role via OIDC."
  type        = string
}

variable "cognito_user_pool_endpoint" {
  description = "The endpoint of the Cognito User Pool for JWT authorization (e.g. cognito-idp.eu-south-1.amazonaws.com/eu-south-1_XXXXX)"
  type        = string
}

variable "cognito_user_pool_client_id" {
  description = "The Cognito User Pool Client ID used as audience for the JWT authorizer"
  type        = string
}

variable "webinar_certificate_min_watch_percentage" {
  description = "Minimum fraction of the webinar duration a user must watch to obtain a certificate (e.g. 0.6 = 60%). Exposed to the webinar certificate Lambda as the MIN_WATCH_PERCENTAGE environment variable."
  type        = number
  default     = 0.6

  validation {
    condition     = var.webinar_certificate_min_watch_percentage > 0 && var.webinar_certificate_min_watch_percentage <= 1
    error_message = "The webinar_certificate_min_watch_percentage must be greater than 0 and less than or equal to 1."
  }
}

variable "enable_waf" {
  type        = bool
  description = "Create the CloudFront WAF web ACL and attach it to the video distribution"
  default     = false
}
