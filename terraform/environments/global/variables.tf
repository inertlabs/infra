variable "aws_region" {
  description = "The AWS region. CloudFront certificates must be issued in us-east-1."
  type        = string
  default     = "us-east-1"
}

### Variables defined below this point are secrets: the Terraform workflow sets them from GitHub

variable "AWS_ACCOUNT_ID" {
  description = "The AWS account ID where Helium infrastructure is deployed"
  type        = string
  sensitive   = true
}

variable "DD_API_KEY" {
  description = "The DataDog API key for sending metrics"
  type        = string
  sensitive   = true
}

variable "DD_APP_KEY" {
  description = "The DataDog Application key for managing resources"
  type        = string
  sensitive   = true
}

variable "GITHUB_PAT" {
  description = "Fine-grained GitHub personal access token with Actions write access to inertlabs repositories"
  type        = string
  sensitive   = true
}
