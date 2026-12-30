variable "environment" {
  description = "The environment"
  type        = string
}

variable "environment_prefix" {
  description = "Prefix used for env in hostnames (empty string when `prod`)"
  type        = string
}

variable "heliumedu_com_cert_arn" {
  description = "The ARN of the <env>heliumedu.com SSL certificate"
  type        = string
}

variable "mcp_heliumedu_com_cert_arn" {
  description = "The ARN of the mcp.<env>heliumedu.com SSL certificate"
  type        = string
}

variable "heliumstudy_com_cert_arn" {
  description = "The ARN of the <env>heliumstudy.com SSL certificate"
  type        = string
}

variable "s3_frontend_app_bucket" {
  description = "The S3 bucket for the Flutter app frontend"
  type        = string
}

variable "s3_frontend_app_website_endpoint" {
  description = "The endpoint for the Flutter app frontend S3 site"
  type        = string
}

variable "s3_ci_frontend_app_website_endpoint" {
  description = "The endpoint for the CI preview Flutter app frontend S3 site"
  type        = string
  default     = null
}

variable "route53_heliumedu_com_zone_id" {
  description = "The Route 53 Zone ID"
  type        = string
}

variable "route53_heliumedu_com_zone_name" {
  description = "The Route 53 zone name"
  type        = string
}

variable "route53_heliumstudy_com_zone_id" {
  description = "The Route 53 Zone ID"
  type        = string
}

variable "route53_heliumstudy_com_zone_name" {
  description = "The Route 53 zone name"
  type        = string
}

variable "api_lb_arn" {
  description = "The ARN of the API ALB"
  type        = string
}

variable "api_lb_dns_name" {
  description = "The DNS name of the API ALB"
  type        = string
}

variable "request_timeout_seconds" {
  description = "Max request duration in seconds. Used for the API and connector origin read timeouts."
  type        = number
  default     = 60
}

variable "connector_enabled" {
  description = "Whether the connector is deployed (its distribution isn't created until it is)"
  type        = bool
}

variable "connector_function_url" {
  description = "The connector Lambda's function URL"
  type        = string
}

variable "connector_origin_secret" {
  description = "The secret CloudFront sends the connector on every request"
  type        = string
  sensitive   = true
}

variable "restore_www_authenticate_lambda_arn" {
  description = "The versioned ARN of the Lambda@Edge function that restores WWW-Authenticate"
  type        = string
}
