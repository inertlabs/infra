variable "environment" {
  description = "The environment"
  default     = "dev-local"
}

variable "environment_prefix" {
  description = "Prefix used for env in hostnames (empty string when `prod`)"
  default     = "dev-local."
}

variable "aws_region" {
  description = "The AWS region"
  default     = "us-east-2"
}

variable "heliumedu_com_zone_id" {
  description = "For non-prod zones, this is used to link the env's subdomain in the parent domain"
  default     = "Z100615238TR7W7P1S38U"
}

variable "heliumedu_dev_zone_id" {
  description = "For non-prod zones, this is used to link the env's subdomain in the parent domain"
  default     = "Z100335833EY5PQF8JAQ9"
}

variable "heliumstudy_com_zone_id" {
  description = "For non-prod zones, this is used to link the env's subdomain in the parent domain"
  default     = "Z03425401GSV48WNSGM14"
}

variable "heliumstudy_dev_zone_id" {
  description = "For non-prod zones, this is used to link the env's subdomain in the parent domain"
  default     = "Z008477635O52YKPGIOZQ"
}
