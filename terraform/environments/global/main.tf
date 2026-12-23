module "datadog" {
  source = "../../modules/global/datadog"

  aws_account_id = var.AWS_ACCOUNT_ID
  github_pat     = var.GITHUB_PAT
}

module "github" {
  source = "../../modules/global/github"
}
