terraform {
  backend "s3" {
    bucket       = "heliumedu-terraform-state"
    key          = "global.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }

  required_version = ">= 1.11.0"
}
