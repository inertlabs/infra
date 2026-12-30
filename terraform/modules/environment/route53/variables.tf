variable "environment" {
  description = "The environment"
  type        = string
}

variable "environment_prefix" {
  description = "Prefix used for env in hostnames (empty string when `prod`)"
  type        = string
}

variable "heliumedu_com_zone_id" {
  description = "For non-prod zones, this is used to link the env's subdomain in the parent domain"
  default     = null
}

variable "heliumedu_dev_zone_id" {
  description = "For non-prod zones, this is used to link the env's subdomain in the parent domain"
  default     = null
}

variable "heliumstudy_com_zone_id" {
  description = "For non-prod zones, this is used to link the env's subdomain in the parent domain"
  default     = null
}

variable "heliumstudy_dev_zone_id" {
  description = "For non-prod zones, this is used to link the env's subdomain in the parent domain"
  default     = null
}

variable "dkim_public_key" {
  description = "The DKIM public key"
  type        = string
  default     = "v=DKIM1;k=rsa;p=MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAynNkRISLXgQy5Y1/NFhlRFS5pUQgiJdc/SE8sP3CLzsQ1u56XmCr3Jpt6wHs8cKxSqXxF1/Vqpf0cOHIWWGKMOqMhFJTPb+10r1xz/nzYhhHwoySLMsPvNUEIF4SV3wmXmbxfQJhgKzYj1zPNdzTY4IjdAxVfNB5/vn73zzOGI6MJfUFuE1Fo4U5Iq30ZKnxNfmz/Tdey81NxIQWNf07yCGMDsHIboa7tpMfNlmiw4HFRceX4Bdin0dzMzSIEQ5OQ/eWBIew12SgsAcDW3FSy2SNiGLLF8P8N30UCYCrofnC4dCd6K0MubyDBokQfuIJ7bYkVSeKVevO8yIO2AET3wIDAQAB"
}
