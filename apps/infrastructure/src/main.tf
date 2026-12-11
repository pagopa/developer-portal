terraform {
  required_version = "~> 1.16.4"

  backend "s3" {}

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.67.0"
    }

    awscc = {
      source  = "hashicorp/awscc"
      version = "~> 1.84.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
  default_tags {
    tags = var.tags
  }
}

provider "awscc" {
  region = var.aws_region
}

provider "awscc" {
  alias  = "eu-central-1"
  region = "eu-central-1"
}

provider "aws" {
  alias  = "us-east-1"
  region = "us-east-1"

  default_tags {
    tags = var.tags
  }
}
provider "aws" {
  alias  = "eu-central-1"
  region = "eu-central-1"

  default_tags {
    tags = var.tags
  }
}

provider "aws" {
  alias  = "eu-south-1"
  region = "eu-south-1"

  default_tags {
    tags = var.tags
  }
}

provider "aws" {
  alias  = "eu-west-3"
  region = var.aws_chatbot_region

  default_tags {
    tags = var.tags
  }
}

provider "awscc" {
  alias  = "eu-west-3"
  region = var.aws_chatbot_region
}

data "http" "docs_redirect_cf_function_code" {
  url = "https://raw.githubusercontent.com/pagopa/docs-redirect/refs/heads/main/dist/rewriter.js"

  request_headers = {
    Accept = "text/plain"
  }
}

# Init IaC resources ##########################################################

module "identity" {
  source            = "./identity"
  github_repository = var.github_repository
}

module "core" {
  source = "./modules/core"

  environment = var.environment
  tags        = var.tags

  dns_domain_name      = var.dns_domain_name
  dns_delegate_records = var.dns_delegate_records

  create_chatbot            = var.create_chatbot
  ac_integration_is_enabled = var.ac_integration_is_enabled
}

module "auth" {
  source = "./modules/auth"

  providers = {
    aws           = aws
    aws.us-east-1 = aws.us-east-1
  }

  environment             = var.environment
  alerting_topic_arn      = module.core.alerting_topic_arn
  dns_domain_name         = var.dns_domain_name
  hosted_zone_id          = module.core.hosted_zone_id
  ses_domain_identity_arn = module.core.ses_domain_identity_arn
}

module "website" {
  source = "./modules/website"

  providers = {
    aws           = aws
    aws.us-east-1 = aws.us-east-1
  }

  environment        = var.environment
  alerting_topic_arn = module.core.alerting_topic_arn
  github_repository  = var.github_repository
  tags               = var.tags

  cdn_custom_headers           = var.cdn_custom_headers
  publish_cloudfront_functions = var.publish_cloudfront_functions
  dns_domain_name              = var.dns_domain_name
  dns_delegate_records         = var.dns_delegate_records
  use_custom_certificate       = var.use_custom_certificate
  hosted_zone_id               = module.core.hosted_zone_id

  cognito_user_pool_id                    = module.auth.cognito_user_pool.id
  cognito_user_pool_client_id             = module.auth.cognito_user_pool.client_id
  cognito_identity_pool_id                = module.auth.cognito_identity_pool_id
  cognito_authenticated_user_role_id      = module.auth.authenticated_user_role_id
  cognito_authenticated_host_user_role_id = module.auth.authenticated_host_user_role_id

  website_is_standalone = var.website_is_standalone
  nextjs_version        = "13.4.19"
  create_chatbot        = var.create_chatbot

  environment_information = {
    prefix          = "devportal"
    env_short       = local.env_short[var.environment]
    location        = var.aws_region
    app_name        = "website"
    instance_number = "01"
    region          = var.aws_region
  }

  next_cms_interlan_alb_dns_name    = module.cms.internal_load_balancer.dns_name
  next_public_feedback_form_enabled = true
  next_public_ff_qualtrics          = true
  next_public_ff_webinars           = true
  next_public_mixpanel_api_host     = var.next_public_mixpanel_api_host
  enable_regional_waf               = var.enable_regional_waf

  vpc = {
    id              = module.cms.vpc.id
    private_subnets = module.cms.vpc.private_subnets
  }

  next_public_soap_api_page_active = true

  webinar_video_api = {
    base_url            = module.video_streaming.video_api_base_url
    interval_in_seconds = 60
    enabled             = true
  }

}

module "cms" {
  source = "./modules/cms"

  providers = {
    aws           = aws
    aws.us-east-1 = aws.us-east-1
  }

  environment       = var.environment
  github_repository = var.github_cms_repository
  tags              = var.tags

  dns_domain_name           = var.dns_domain_name
  dns_domain_name_cms       = var.dns_domain_name_cms
  hosted_zone_id            = module.core.hosted_zone_id
  alerting_topic_arn        = module.core.alerting_topic_arn
  ac_integration_is_enabled = var.ac_integration_is_enabled
  ac_base_url_param         = var.ac_integration_is_enabled ? module.active_campaign[0].base_url_param : null
  ac_api_key_param          = var.ac_integration_is_enabled ? module.active_campaign[0].api_key_param : null
  cms_app_image_tag         = var.cms_app_image_tag
  cms_ecs_desired_count     = var.cms_ecs_desired_count
  rds_scaling_configuration = var.rds_cms_scaling_configuration
}

module "chatbot" {
  count  = var.create_chatbot ? 1 : 0
  source = "./modules/chatbot"
  providers = {
    aws             = aws
    aws.eu-west-3   = aws.eu-west-3
    awscc           = awscc
    awscc.eu-west-3 = awscc.eu-west-3
    aws.us-east-1   = aws.us-east-1
  }

  aws_chatbot_region = var.aws_chatbot_region
  environment        = var.environment
  alerting_topic_arn = module.core.alerting_topic_arn
  tags               = var.tags

  s3_bucket_name_static_content = module.website.website_standalone_bucket.name
  dns_chatbot_hosted_zone       = module.core.dns_chatbot_hosted_zone
  cognito_user_pool             = module.auth.cognito_user_pool
  vpc                           = module.cms.vpc
  security_groups               = module.cms.security_groups
  dns_domain_name               = var.dns_domain_name
  ecs_redis                     = var.chatbot_ecs_redis
  github_repository             = var.github_repository
  ecs_monitoring                = var.chatbot_ecs_monitoring
  models                        = var.chatbot_models
  enable_waf                    = var.enable_regional_waf

  hosted_zone_id = module.core.hosted_zone_id
}

module "cicd" {
  source = "./modules/cicd"

  environment = var.environment
  environment_information = {
    prefix          = "devportal"
    env_short       = local.env_short[var.environment]
    location        = var.aws_region
    app_name        = "cicd"
    instance_number = "01"
  }

  tags = var.tags

  create_chatbot    = var.create_chatbot
  vpc               = module.cms.vpc
  security_groups   = var.create_chatbot ? merge(module.cms.security_groups, module.chatbot[0].security_groups) : module.cms.security_groups
  redis_port        = var.chatbot_ecs_redis.port
  github_repository = var.github_repository

  opennext_cdn_distribution_id = module.website.opennext_cdn_distribution_id

  assets_opennext_bucket      = module.website.assets_opennext_bucket
  website_standalone_bucket   = module.website.website_standalone_bucket
  lambda_code_opennext_bucket = module.website.lambda_code_opennext_bucket
  lambda_initializer_arn      = module.website.lambda_initializer.arn

  website_is_standalone = var.website_is_standalone

  chatbot_env_vars = var.create_chatbot ? module.chatbot[0].lambda_env_variables : {}
}

module "active_campaign" {
  count  = var.ac_integration_is_enabled ? 1 : 0
  source = "./modules/active_campaign"

  environment        = var.environment
  alerting_topic_arn = module.core.alerting_topic_arn
  tags               = var.tags

  cognito_user_pool         = module.auth.cognito_user_pool
  webinar_subscriptions_ddb = module.website.webinar_subscriptions_ddb
}

module "docs_redirect" {
  count  = var.docs_redirect_is_enabled ? 1 : 0
  source = "./modules/docs_redirect"
  providers = {
    aws           = aws
    aws.us-east-1 = aws.us-east-1
  }

  cloudfront_function_code = data.http.docs_redirect_cf_function_code.response_body

  environment = var.environment
  tags        = var.tags
}


module "video_streaming" {
  source = "./modules/video_streaming"

  providers = {
    aws            = aws.eu-central-1
    aws.us-east-1  = aws.us-east-1
    aws.eu-south-1 = aws.eu-south-1
  }

  project_name = "devportal-${local.env_short[var.environment]}"
  ivs_channels = {
    "channell-01" = {
      name = "channel-01"
    }
  }

  custom_domain_name = "video.${var.dns_domain_name}"
  route53_zone_id    = module.core.hosted_zone_id
  environment        = var.environment
  alerting_email     = module.core.alerting_email
  strapi_api_url     = "https://${keys(var.dns_domain_name_cms)[0]}"
  github_repository  = var.github_repository

  cognito_user_pool_endpoint  = module.auth.cognito_user_pool.endpoint
  cognito_user_pool_client_id = module.auth.cognito_user_pool.client_id

  enable_waf = var.enable_regional_waf
}

################################################################################
# DevOps Agent
################################################################################
module "devops_agent" {
  count  = var.create_devops_agent ? 1 : 0
  source = "./modules/devops_agent"

  providers = {
    aws         = aws
    aws.service = aws
    awscc       = awscc.eu-central-1
  }

  agent_space_name = "DevPortalAgentSpace"

  agent_space_description = "Space for DevOps agent of Developer Portal"

  tags = var.tags
}

################################################################################
# dos68k Chatbot API
################################################################################
module "dos68k_chatbotapi" {
  source = "./modules/dos68k_chatbotapi"

  count = var.create_dos68k_chatbotapi ? 1 : 0

  environment     = var.environment
  dns_domain_name = var.dns_domain_name

  vpc = {
    id              = module.cms.vpc.id
    private_subnets = module.cms.vpc.private_subnets
  }

  ecs_chatbotapi = var.ecs_chatbotapi

  redis_host                  = var.create_chatbot ? module.chatbot[0].redis_nlb_dns_name : ""
  redis_nlb_security_group_id = var.create_chatbot ? module.chatbot[0].security_groups.redis : ""

  enable_scheduled_scaling = var.ecs_chatbotapi_enable_scheduled_scaling
}

##################
### AWS Backup ###
##################

module "backup_eu_south_1" {
  count  = var.enable_backup ? 1 : 0
  source = "./modules/backup"

  providers = {
    aws = aws.eu-south-1
  }

  environment = local.env_short[var.environment]
  region      = "eu-south-1"
}

module "backup_eu_central_1" {
  count  = var.enable_backup ? 1 : 0
  source = "./modules/backup"

  providers = {
    aws = aws.eu-central-1
  }

  environment = local.env_short[var.environment]
  region      = "eu-central-1"
}

module "regional_waf" {
  count  = var.enable_regional_waf ? 1 : 0
  source = "./modules/waf"

  providers = {
    aws = aws.eu-south-1
  }

  # Keep the deployed ACL and CloudWatch metric names across the address move.
  environment        = var.environment
  name               = "devportal-${var.environment}-public-alb-waf"
  metric_name_prefix = "devportal-${var.environment}-alb"

  alerting = {
    topic_arn = module.core.alerting_topic_arn
  }
  associated_resource_arns = merge(
    {
      cms             = module.cms.public_load_balancer_arn
      webinar_metrics = module.video_streaming.webinar_metrics_stage_arn
    },
    var.create_chatbot ? { langfuse = module.chatbot[0].langfuse_load_balancer_arn } : {}
  )
  # WAF samples can include API keys sent to the webinar metrics stage.
  sampled_requests_enabled = false
  tags                     = var.tags
}