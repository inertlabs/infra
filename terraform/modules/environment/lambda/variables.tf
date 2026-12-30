variable "environment" {
  description = "The environment"
  type        = string
}

variable "connector_version" {
  description = "The connector version (its functions and distribution aren't created until it's set)"
  type        = string
  default     = null
}

variable "route53_heliumedu_com_zone_name" {
  description = "The Route 53 zone name"
  type        = string
}

variable "request_timeout_seconds" {
  description = "How long a request may take, in seconds"
  type        = number
}

variable "max_concurrency" {
  description = "The most requests the connector serves at once"
  type        = number
  default     = 20
}

variable "sentry_dsn" {
  description = "The connector's Sentry DSN for error tracking"
  type        = string
  default     = null
  sensitive   = true
}
