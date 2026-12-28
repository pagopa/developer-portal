# infrastructure

## 15.1.0

### Minor Changes

- 8fa1a37: Removed unused webinar environment variables from the OpenNext Lambda configuration.

## 15.0.0

### Major Changes

- b247021: Upgrade Terraform Lambda and DynamoDB modules and migrate their state addresses, while removing deprecated AWS provider arguments.

## 14.18.0

### Minor Changes

- 1b52274: Enforce TLS on the Langfuse ElastiCache cluster by setting transit encryption mode to required and enabling TLS on the Langfuse Redis clients

## 14.17.0

### Minor Changes

- 9258971: Upgrade the Chatbot API Gateway custom domain and Webinar metrics REST API to the PFS post-quantum TLS 1.2/1.3 security policy `SecurityPolicy_TLS13_1_2_PFS_PQ_2025_09`.
- b64e9dd: Disable the DOS68K chatbot API in development and production environments.
- 52fda00: Upgrade the CMS and Langfuse public ALB HTTPS listeners to the post-quantum TLS 1.2/1.3 security policy `ELBSecurityPolicy-TLS13-1-2-Res-PQ-2025-09`.

### Patch Changes

- 792c895: Set the shared regional WAF's `SizeRestrictions_BODY` rule to count, allowing Strapi image uploads without blocking matching requests.

## 14.16.1

### Patch Changes

- e873e6b: Increase Langfuse ClickHouse ECS task and container memory from 4 GB to 8 GB to fix out-of-memory kills (exit code 137)

## 14.16.0

### Minor Changes

- 946e821: Enable blocking mode for all WAF rules in production and remove the WAFs from dev and uat
- 6048d83: Disable the default execute-api endpoint on the chatbot and dos68k REST APIs, enforce TLS 1.2 on the webinar metrics REST API default endpoint (still used by external clients), and codify the TLS 1.2 policy on the chatbot custom domain.
- 5201aa9: Update the infrastructure configuration for the `NEXT_PUBLIC_FF_QUALTRICS` feature flag.

## 14.15.0

### Minor Changes

- 8a727a7: Restrict the docs.pagopa.it CloudFront distribution GitBook origin to HTTPS-only with TLSv1.2.
- 5d6e235: Increase the webinar metrics Lambda CloudWatch log group retention from 14 to 30 days.

## 14.14.0

### Minor Changes

- 7af3530: Restrict GitHub Actions token permissions to the minimum required by each workflow job.

## 14.13.0

### Minor Changes

- 202193d: Add optional Regional WAF integration for the OpenNext website.

## 14.12.0

### Minor Changes

- 464f8ce: Add count-only WAF monitoring for the production CMS and Langfuse public load balancers.

## 14.11.0

### Minor Changes

- 46a3a7b: Remove obsolete Matomo environment variables from the CloudFront configuration.
- 020ba9e: Enable the webinars feature flag in all environments.

## 14.10.0

### Minor Changes

- 43b7fdf: Add CloudWatch alarms for Langfuse ClickHouse running task counts.
- 93abc71: Schedule the chatbot vector index refresh to run every Monday at 2:00 AM UTC.

## 14.9.0

### Minor Changes

- caf9bac: Ensure the webinar heartbeat S3 bucket retains its AWS Backup tag in production.

## 14.8.0

### Minor Changes

- e0616e5: feat(video-streaming): Set configurable minimum watch percentage for certificate generation.

  We introduced the `webinar_certificate_min_watch_percentage` configuration variable for the Video Streaming module. This allows administrators to globally control the minimum fraction of a webinar required for a user to be eligible for a certificate (e.g., 0.6 for 60%).

  This change also ensures the `MIN_WATCH_PERCENTAGE` environment variable is explicitly set in the webinar certificate Lambda, preventing a resource removal issue seen in Terraform plans.

### Patch Changes

- 423baf8: Remove the unused FETCH_FROM_STRAPI environment variable.

## 14.7.0

### Minor Changes

- f6dd629: Configure CORS on the CMS media library CloudFront response headers policy so the portal and CMS domains can load media assets.
- 63ef0dd: Tag the production Langfuse ClickHouse EFS file system for backups.

## 14.6.0

### Minor Changes

- a0d5ae3: Prevent overlapping ClickHouse tasks during Langfuse deployments by setting deployment maximum/minimum healthy percentages to 100/0 and disabling Availability Zone rebalancing. ClickHouse deployments now stop the existing task before starting its replacement, causing brief downtime.

  Enable deployment circuit breakers for ClickHouse, Langfuse web, and Langfuse worker. Automatically roll back failed web and worker deployments, but leave rollback disabled for ClickHouse.

### Patch Changes

- 51fa7e0: Enable point-in-time recovery for production chatbot DynamoDB tables and tag production DynamoDB tables for backups.

## 14.5.0

### Minor Changes

- 7390d8a: Tag the production CMS and website static-content S3 buckets for backups, and enable versioning on the website bucket.

## 14.4.0

### Minor Changes

- 1848b7f: Add the `Backup=True` tag to the production CMS and Langfuse Aurora clusters to support backup management.

## 14.3.1

### Patch Changes

- 5b8dcb4: Redeploy the webinar metrics API when its resource, method, or integration configuration changes.
- 5b8dcb4: Remove unused IVS_CHANNEL_ARN environment variable and webinar_metrics_channel_key parameter from video streaming Terraform module.

  The Lambda function webinar_metrics no longer uses the IVS_CHANNEL_ARN environment variable. Clean up unused variables in:

  - `apps/infrastructure/src/modules/video_streaming/lambda.tf` - removed IVS_CHANNEL_ARN from environment variables
  - `apps/infrastructure/src/modules/video_streaming/variables.tf` - removed webinar_metrics_channel_key variable
  - `apps/infrastructure/src/main.tf` - removed webinar_metrics_channel_key parameter
  - `apps/infrastructure/src/modules/video_streaming/README.md` - removed variable documentation

## 14.3.0

### Minor Changes

- 6581832: Add regional AWS Backup plans and vaults in `eu-south-1` and `eu-central-1`, with daily snapshots, 35-day retention, governance-mode Vault Lock, and SNS notifications for failed or expired jobs. Select resources tagged `Backup=True` and grant the backup role S3 backup permissions. Enable versioning and the backup-selection tag for the production video recordings bucket, and expose backup plan, vault, role, and notification topic details in Terraform outputs.
- d1d9745: Remove the unused webinar heartbeat ingest URL from the website infrastructure configuration.
- b20dba1: Enable the webinar heartbeat in production.

## 14.2.2

### Patch Changes

- 65d1dfd: Extend Langfuse database backups to 35 days in production and 7 days in other environments.

## 14.2.1

### Patch Changes

- f651807: Enable point-in-time recovery for webinar DynamoDB tables.
- 6ddf6bc: Add Qualtrics and webinars feature-flag configuration to the website deployment, enabled in the dev environment.

## 14.2.0

### Minor Changes

- 8c59763: Update the development CMS deployment to use a newer application image.

## 14.1.0

### Minor Changes

- 52b3f4a: Update the default Mixpanel API endpoint to the EU host for infrastructure deployments.
- 9e9dc60: Update the website deployment to use the DX OpenNext module with the CloudFront cache behavior changes.
- a8c14b4: Configure the OpenNext deployment with the Mixpanel API host and project token.

### Patch Changes

- 662c6ba: Protect the CMS database from deletion and extend automated backup retention.
- 8b725bf: - Update Cognito custom parameter and add webinar monitoring consent
  - Add PDF download and webinar certificate functionality
  - Add LiveWebinarWarningBanner and its Storybook story
  - Add CertificateBanner and its Storybook story
  - Show webinar monitoring components only when the feature flag is enabled
  - Add consent popup when subscribing to a webinar
  - Add parameters to the heartbeat API call
  - Add webinar certificate list page, shown only when the feature flag is enabled

## 14.0.0

### Major Changes

- f8d8d73: Add webinar certificate eligibility support with a new Lambda function and Terraform deployment in eu-south-1.

### Minor Changes

- a65ffb3: Upgrade Terraform to 1.16.4 and the AWS provider to 6.67.0, and refresh infrastructure module documentation.
- 98f3a6d: Expose the video API base URL to the website runtime configuration
- 6983fe9: Add `first_login` custom attribute schema to Cognito User Pool
- ec02020: Update the allowed email domains for user signup.

### Patch Changes

- f5137c1: Fix the webinar certificate Lambda path used by the infrastructure deployment.

## 13.5.0

### Minor Changes

- 2ccf9b5: Set the "delete protection" to main resources: DynamoDB tables, RDS and Aurora databases and Load balancer.

## 13.4.0

### Minor Changes

- d0569fb: Update elastic chache version to 9.1 since we were using a deprecated version
- f6be60a: Update dos68k docker image version.

## 13.3.0

### Minor Changes

- 0abff4d: Bash scripts to enable ALB access logs and athena table to query them.
- 7fc3392: Update max ACU from 3 to 6 for the CMS Aurora RDS cluster.

## 13.2.0

### Minor Changes

- b1a3a65: Alarms for lambda chatbot index and dead letter queue to collect failing messages
- 87e7115: Bash script to help redrive SQS messages from the AC resync DLQ.

## 13.1.0

### Minor Changes

- cca2f74: Update clickhouse EFS throughput mode to spare some bread
- 98a82a6: Update some cloudwatch alarms and create those missed.
- d9b8772: Set Strapi CMS desired task count to 2 in production only

## 13.0.0

### Major Changes

- a4f4ae8: Refactor SNS topics for alerting by centralizing CloudWatch alarm notifications to a shared SNS topic managed by the core infrastructure module.
- c8eb697: Add new custom field 'webinar_monitoring_accepted' to cognito user

### Minor Changes

- 0d786f6: Configure envarionment variables in langfuse worker to allow traces export and download
- af1235c: Update ECS task to 512.0 vCPU/1024 MB memory
- fc59a1f: Scale down all ECS services running langfuse to zero tasks running outside working hours. Services are: web, worker and clickhouse.
- ee2790c: Refactor CloudWatch alarms to reduce noise
- 13c7b29: Remove module introduced to create a temporary strapi instance for version 5.xx migration.
- 8e67d7b: Setup AWS DevOps agent in eu-central-1 to monitor resources and help troubleshooting.
- ff82a58: Update clickhouse memory assigned quota based on trusted advisor recommendation
- 7146517: Trusted Advisor via cost optimization hub suggests to right size the ecs redis task used as vector database
- a0a36f5: Update dos68k chatbot task definition with new image and required environment variables.
- db1d053: Update dos68k image version and task definition environment variables

## 12.0.0

### Major Changes

- dc2096d: Chatbot lambda monitor

### Minor Changes

- 99862c3: New feature flag NEXT_PUBLIC_WEBINAR_HEARTBEAT_ENABLED to enable webinar heartbeat
- dc2096d: Scale down langfuse 2 in DEV only
- b374767: Set cors headers in strapi cms through AWS alb
- 0bf21a4: Removes AWS resources used to deploy langfuse 2.xx. We migrated recently to langfuse 3.xx
- dc2096d: New env variable in lambda evaluate and api with location for vertex api. Removed google api keys
- f27bc04: Cloud front distribution for static content costom error response for 403 error to map it to 404 so browsers receive the semantically correct response.
- dc2096d: Update clickhouse cpu
- dc2096d: Update chb_model id value
- de7726f: Update Terraform state locking to use S3-native locking. The existing DynamoDB `terraform-lock` table remains in place for now and will be removed in a follow-up change.
- dc2096d: Update Langfuse clickhouse EFS from bursting to elastic.
- dc2096d: Fix missed iam resource in lambda evaluate and index.

### Patch Changes

- dc2096d: Update clickhouse task definition ram and cpu

## 11.3.0

### Minor Changes

- 8940f72: Update S3 video recording resource base policy to allow the role ContentManager\* to upload files.

## 11.2.0

### Minor Changes

- 6d58887: Dos68 API Gateway configuration based on openapi.json file instead of Terraform resources and proxies
- b26e564: Refactor module strapi_migration to create a temporary strapi4 stack as a backup to migrate to strapi v5

## 11.1.0

### Minor Changes

- d64e0fa: removes the AWS infrastructure components to test the new version of Strapi 5 whilst retaining the previous version
- ce75bdb: Poc dos68k chatbot with new infrastructure module.

## 11.0.0

### Major Changes

- c76af59: - Refactor: new module auth where we moved the developer portal cognito user pool.
  - ApiGw http api with cognito auth to expose the webinar ingest url.

### Minor Changes

- 452e439: Fix static-content cloudfront security headers
- d6af739: Update lambda function code since the athena query it has to execute changed.

## 10.2.0

### Minor Changes

- c46ac66: Open next new env variable the client needs to send webinar metrics.

## 10.1.0

### Minor Changes

- 3259512: CloudFront security headers to prevent clickjacking

## 10.0.0

### Major Changes

- ec4f8bd: Infrastructure to store webinars view metrics in S3

### Minor Changes

- a8321ba: New env variable for chatbot-api chb-use-multirag
- 2c47a12: Lambda evaluate new env variables ragas max workers and max retries

## 9.1.0

### Minor Changes

- 54b0b3c: Overwrite cloufront Server http header for all distribution

## 9.0.0

### Major Changes

- 9546f7b: Fix iam policy deploy website to allow deploy cognito functions too.
- 6d0c7d9: Lambda function and api gateway rest api to query ivs metrics

### Minor Changes

- 7b2f733: Removed cloudfront function build. From now on we'll just go with java script
- d0b8a1c: Github action to deploy cognito functions

## 8.3.0

### Minor Changes

- 0a34321: Lambda active campaigns update environment variables

## 8.2.0

### Minor Changes

- 2081c9b: Cleanup resources poc option 4 webinars metrics
- 3a2b89f: Add "preferred_language" custom field to cognito_user schemas

## 8.1.0

### Minor Changes

- cbff12b: Add Langfuse web v3
- cbff12b: Add RDS instance for Langfuse
- fe78f6a: Fix strapi v5 ecs task role iam policy

## 8.0.0

### Major Changes

- eb00a2f: Update aws terraform provider to version 6.x.x

### Minor Changes

- fcd57c1: Fix some warning popped up after AWS provider migration
- 2f5fd3e: PoC to test option 3 and 4 described in RFC: RFC-DEV 048
- a092bb0: Removed unused IAM user DevPortal
- c103445: Add Langfuse worker to the Fargate task
- 3c512ab: Removed terraform warning for derecation or missed and wrong attribute.

### Patch Changes

- eb00a2f: Update terraform provider to the latest available version.

## 7.1.0

### Minor Changes

- a660a7b: Fix terraform code since the apigateway deployment does not support anymore the attribute stage. Stage is a resource itself.
- 320da57: Removed strapi api key env variable in lambda chatbot
- a639266: New S3 trigger for lambda chatbot index: changes on file main-guide-versions-dirNames-to-remove.json
- ecf7bb9: Temporary infra to host strapiv5 for testing
- 5f5dc68: Update lambda env variables with new gemini models.

## 7.0.0

### Major Changes

- 3799b28: Add new custom field 'survey_accepted' to cognito user

## 6.1.1

### Patch Changes

- 6589094: Fix disable_custom_validator env variable default value

## 6.1.0

### Minor Changes

- e4d1be2: Add ElastiCache resource into the Langfuse module
- 36fdb33: Add S3 bucket into the Langfuse module
- 23e5cdb: Lambda ivs change source and file path
- 795a779: Add RDS instance for Langfuse
- 4ba391b: Add NEXT_PUBLIC_WEBSITE_BASE_URL to website environment variables

### Patch Changes

- 11e4d0f: Create a new Langfuse module. Add the Clickhouse service to ECS.

## 6.0.0

### Major Changes

- 4138d59: New lambda function to notify IVS end of streaming.

## 5.3.0

### Minor Changes

- 1447dad: Strapi env variable disable_custom_validator = var.environment == "dev" ? "True" : "Fasle"
- 2bd346d: Rightsize cpu and memory langfuse ecs task

### Patch Changes

- 2536043: Assignt cors policy to the cloudfront distribution for video streaming

## 5.2.0

### Minor Changes

- 055fea6: Update env variable CHB_MODEL_MAXTOKENS
- a2828db: Dead letter queue for the lambda chabot evaluate.

## 5.1.0

### Minor Changes

- 03f36f7: Lambda evaluate update memori size and env variables.
- 76096c3: ECR chatbot repository tags immutable
- cdda8f5: Change IAM policy to allow lambda api to read static contents from S3
- ffd44ff: Lambda chatbot index update timeout

## 5.0.0

### Major Changes

- 070e4a1: Cloudfront distribution for video streaming
- 3cacbdb: New module that creates aws ivs channels

### Minor Changes

- fea763f: Optional custom domain for cloudfront video streaming distribution

### Patch Changes

- 492fa6c: Use the registry release of the opennext terraform module
- 0d6bb25: Changed CHB_MAX_TOKENS env var to 2048

## 4.0.0

### Major Changes

- d4bc174: New lambda function chatbot reindex

## 3.1.0

### Minor Changes

- c9dfb90: Fix lost configuration with gemini models 2.5
- 3010e2b: Update github action Sync gitdocs to allow to invalidate opennext cloudfront cache invalidation
- f0eafcf: Lambda evaluate errors alarm
- c2ff087: Increased the lambda evaluate timeout from 30 sec to 120 sec
- 9aa6e49: Update lambda runtime from 20 to 22 lambda(s) opennext
- a9113ff: Update lambda functions deprecated runtime
- c896c5f: Refactort and renamed website cloudwatch dashboard.
- ad03523: Fix permissions in static content s3 bucket that allows to list content through cloudfront.

### Patch Changes

- dc43c81: add dynamodb TTL

## 3.0.0

### Major Changes

- 8ea97a0: Change the evaluate sqs queue to ordered fifo.

## 2.1.4

### Patch Changes

- a4a3541: Update references to old secret

## 2.1.3

### Patch Changes

- 9098926: Added permissions on static contents and chatbot lambdas to reindexing iam role
- 9b8abaa: Added ALLOW_CRAWLER env variable to opennext server lambda
- 7baeb0c: Add role for chatbot reindexing action

## 2.1.2

### Patch Changes

- 0a87d37: Fixed codebuild cicd lambda permissions

## 2.1.1

### Patch Changes

- 13a91da: Change rewriter function code path

## 2.1.0

### Minor Changes

- 10064fe: Scale out ECS cms service in production in order to always have at least 2 tasks running with the possibility to go up till 10.

## 2.0.0

### Major Changes

- 46efed7: Introduce the standalone deployment of the website

### Minor Changes

- e7a23d5: Calls the response evaluation function only if the queries of the day are less than CHB_MAX_DAILY_EVALUATIONS env var.
- 5cc13f4: Extracted chatbot lambda resources from module

### Patch Changes

- 0e8011b: Fix website bucket policy resources
- 1d8988a: add user feedback to PATCH /sessions/{sessionId}/queries/{id} API
- 6061915: insert CHB_AWS_SSM prefix for the env vars whose value is an SSM path
- 7c36bf5: Disable ECS autoscaling in dev

## 1.7.2

### Patch Changes

- d212a8f: Set minimum tls version of cloudfront distributions to TLS 1.2

## 1.7.1

### Patch Changes

- 79e8e16: Add local variable and new script for Matomo tag manager

## 1.7.0

### Minor Changes

- 187a6e5: Removed docs-redirect submodule and getting the cloudfront function code from github
- 7dd971c: Added docs redirect infrastructure

### Patch Changes

- ba335c4: Fixed codebuild cicd lambda permissions
- a2b334d: Added GCP project id ssm parameter

## 1.6.1

### Patch Changes

- 9410de4: Added chatbot env vars to codebuild project

## 1.6.0

### Minor Changes

- 1333a4b: Active campaign resync lambda implemented

### Patch Changes

- cd06c06: Enabled active campaign syncer on prod

## 1.5.0

### Minor Changes

- 2345af9: Implemented llm monitoring with LangFuse

### Patch Changes

- 22aea81: Change ac sync lambda handler to index.sqsQueue
- 8664295: Use the ddb stream event id as message group id in sqs
- 8f7d007: Added environment variables that allow strapi to integrate with active campaign

## 1.4.0

### Minor Changes

- e1f67d6: Implemented active campaign syncer infrastructure
- e623940: Langfuse infrastructure implemented

### Patch Changes

- bbe33fc: Fix img_src CSP directive to see also in Dev the images inserted using production's CMS
- 94ca22c: Added permissions to deploy the ac sync lambdas via GH actions

## 1.3.0

### Minor Changes

- e5e9647: Production deployment enabled

### Patch Changes

- 30fbfe5: Chatbot lambda is now kept warm by invoking it every 3 minutes
- b63169d: Added chatbot cloudwatch dashboards and alarms
- a80753c: Presidio

## 1.2.0

### Minor Changes

- 064366d: Using codebuild for actions demanding high disk usage and private AWS networking

## 1.1.0

### Minor Changes

- d6f0518: Allowing the usage of Google Gemini generation and embedding models

## 1.0.0

### Major Changes

- 506f225: Use the rest api gateway and complete the chatbot backend infrastructure scaffolding

## 0.12.0

### Minor Changes

- 1ef5143: Disabled user sign-up in development environment

## 0.11.0

### Minor Changes

- 61e4f75: Avoid list of medialibrary objects to be served on medialibrary root url

## 0.10.0

### Minor Changes

- afd99d2: create AWS S3 bucket for LLamaIndex

## 0.9.0

### Minor Changes

- b542b9a: Fix otp duration issue

### Patch Changes

- 49afb3f: Changed cognito-functions deployment parameters

## 0.8.0

### Minor Changes

- 4028890: Removed DGS developers IAM users
- 4f58966: Set the validity duration of the MFA code

## 0.7.0

### Minor Changes

- 2411a44: Added GH actions to redeploy latest tag when deploying from CMS

## 0.6.0

### Minor Changes

- 0d7a50b: Fix hosts iam role to allow subscription to webinars (dynamodb permissions)

## 0.5.8

### Patch Changes

- dde3033: [DEV-1616] Created dynamodb table containing webinar subscriptions
- f45acd8: Update devportal_authenticated_user IAM role

## 0.5.7

### Patch Changes

- abb1bd6: Add player.vimeo.com domain to CSP

## 0.5.6

### Patch Changes

- d8c8e9e: Add GOOGLE_OAUTH_REDIRECT_URI env

## 0.5.5

### Patch Changes

- 54224ae: [DEV-1464] Ignore changes on task definition

## 0.5.4

### Patch Changes

- a7f9bc5: [DEV-1574] Increase `desired_count` of cms-ecs in production

## 0.5.3

### Patch Changes

- aa4766a: [DEV-1562] Fix cms task definition template secret values about login with google on the cms

## 0.5.2

### Patch Changes

- 93deedc: [DEV-1562] Move parameters to secrets section to fix issue about login with google on strapi

## 0.5.1

### Patch Changes

- df5ee9e: [DEV-1562] Add cms*google*\* parameters to ecs_task_execution role

## 0.5.0

### Minor Changes

- 2ba6415: Add OAuth parameters to allow login using Google accounts
- d966a41: Link metric alarms to a SNS topic

## 0.4.0

### Minor Changes

- 726ff18: Create SNS topic and subscription for cloudwatch metric alarms

## 0.3.2

### Patch Changes

- 0ba22dd: Allow fetching images from DevPortal subdomains

## 0.3.1

### Patch Changes

- ecf2fc4: Update CDN url using the new DNS in task definition
- 6be6508: Configure a CDN alias and add a DNS A record to ensure the DNS is accessible

## 0.3.0

### Minor Changes

- b4f0221: Create DNS for CMS Media Library and link it to the CDN

## 0.2.0

### Minor Changes

- 60e0be7: [DEV-1489] - Add Active Campaign records

## 0.1.2

### Patch Changes

- fd08262: [DEV-1525] Enable auto_minor_version_upgrade to cms database

## 0.1.1

### Patch Changes

- 4742742: Fix deploy_infra workflow, moving working_directory to single step

## 0.1.0

### Minor Changes

- f250a26: Move the infrastructure within the monorepo (`apps/infrastructure`)

### Patch Changes

- e1c3796: [DEV-1503] Add googleusercontent to trusted domains in img-src within CSP
