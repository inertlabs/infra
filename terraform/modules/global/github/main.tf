data "aws_caller_identity" "current" {}

locals {
  account_id = data.aws_caller_identity.current.account_id

  # GitHub's immutable subjects carry the owner's and repo's IDs: `gh api repos/<repo>/actions/oidc/customization/sub`
  subject_prefix = {
    connector = "repo:inertlabs@33817099/connector@1437758972"
    frontend  = "repo:inertlabs@33817099/frontend@1055761707"
    infra     = "repo:inertlabs@33817099/infra@111345809"
    platform  = "repo:inertlabs@33817099/platform@111345658"
    www       = "repo:inertlabs@33817099/www@1231573397"
  }

  ecr_repository_arn = "arn:aws:ecr-public::${local.account_id}:repository/helium"
  artifact_bucket    = "arn:aws:s3:::heliumedu"

  roles = {
    connector = {
      subjects = ["${local.subject_prefix.connector}:ref:refs/heads/develop"]
      policy   = data.aws_iam_policy_document.connector.json
    }
    frontend = {
      subjects = ["${local.subject_prefix.frontend}:ref:refs/heads/develop"]
      policy   = data.aws_iam_policy_document.frontend.json
    }
    frontend-branches = {
      subjects = ["${local.subject_prefix.frontend}:ref:refs/heads/*"]
      policy   = data.aws_iam_policy_document.frontend_branches.json
    }
    frontend-integration = {
      subjects = ["${local.subject_prefix.frontend}:ref:refs/heads/*", "${local.subject_prefix.frontend}:pull_request"]
      policy   = data.aws_iam_policy_document.ecr_login.json
    }
    platform = {
      subjects = ["${local.subject_prefix.platform}:ref:refs/heads/develop"]
      policy   = data.aws_iam_policy_document.platform.json
    }
    prune-artifacts = {
      subjects = ["${local.subject_prefix.infra}:ref:refs/heads/main"]
      policy   = data.aws_iam_policy_document.prune_artifacts.json
    }
    terraform-apply = {
      subjects = ["${local.subject_prefix.infra}:ref:refs/heads/main"]
    }
    terraform-plan = {
      subjects = ["${local.subject_prefix.infra}:ref:refs/heads/*", "${local.subject_prefix.infra}:pull_request"]
      policy   = data.aws_iam_policy_document.terraform_plan.json
    }
    www = {
      subjects = ["${local.subject_prefix.www}:ref:refs/heads/main"]
      policy   = data.aws_iam_policy_document.www.json
    }
  }
}

resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

data "aws_iam_policy_document" "assume_role" {
  for_each = local.roles

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values   = each.value.subjects
    }
  }
}

resource "aws_iam_role" "github" {
  for_each = local.roles

  name               = "helium-github-${each.key}"
  assume_role_policy = data.aws_iam_policy_document.assume_role[each.key].json
}

resource "aws_iam_role_policy" "github" {
  for_each = { for name, role in local.roles : name => role.policy if can(role.policy) }

  name   = "helium-github-${each.key}-policy"
  role   = aws_iam_role.github[each.key].id
  policy = each.value
}

resource "aws_iam_role_policy_attachment" "terraform_apply" {
  role       = aws_iam_role.github["terraform-apply"].name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

resource "aws_iam_role_policy_attachment" "terraform_plan" {
  role       = aws_iam_role.github["terraform-plan"].name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}
