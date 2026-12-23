data "aws_iam_policy_document" "terraform_plan" {
  statement {
    sid       = "RefreshSecretVersions"
    actions   = ["secretsmanager:GetSecretValue"]
    resources = ["arn:aws:secretsmanager:*:${local.account_id}:secret:*/helium*"]
  }
}

data "aws_iam_policy_document" "prune_artifacts" {
  statement {
    sid       = "PruneImages"
    actions   = ["ecr-public:DescribeImages", "ecr-public:BatchDeleteImage"]
    resources = ["${local.ecr_repository_arn}/*"]
  }

  statement {
    sid       = "ListPackages"
    actions   = ["s3:ListBucket"]
    resources = [local.artifact_bucket]
  }

  statement {
    sid       = "PrunePackages"
    actions   = ["s3:DeleteObject"]
    resources = ["${local.artifact_bucket}/helium/connector/*"]
  }
}

data "aws_iam_policy_document" "ecr_login" {
  statement {
    sid       = "LogInToEcr"
    actions   = ["ecr-public:GetAuthorizationToken", "sts:GetServiceBearerToken"]
    resources = ["*"]
  }
}

data "aws_iam_policy_document" "invalidate_cloudfront" {
  statement {
    sid       = "FindDistribution"
    actions   = ["cloudfront:ListDistributions"]
    resources = ["*"]
  }

  statement {
    sid       = "InvalidateDistribution"
    actions   = ["cloudfront:CreateInvalidation"]
    resources = ["arn:aws:cloudfront::${local.account_id}:distribution/*"]
  }
}

data "aws_iam_policy_document" "platform" {
  source_policy_documents = [data.aws_iam_policy_document.ecr_login.json]

  statement {
    sid = "PublishImages"
    actions = [
      "ecr-public:BatchCheckLayerAvailability",
      "ecr-public:CompleteLayerUpload",
      "ecr-public:DescribeImages",
      "ecr-public:InitiateLayerUpload",
      "ecr-public:PutImage",
      "ecr-public:UploadLayerPart",
    ]
    resources = ["${local.ecr_repository_arn}/platform-*"]
  }
}

data "aws_iam_policy_document" "frontend" {
  source_policy_documents = [
    data.aws_iam_policy_document.ecr_login.json,
    data.aws_iam_policy_document.invalidate_cloudfront.json,
  ]

  statement {
    sid = "PublishImage"
    actions = [
      "ecr-public:BatchCheckLayerAvailability",
      "ecr-public:CompleteLayerUpload",
      "ecr-public:InitiateLayerUpload",
      "ecr-public:PutImage",
      "ecr-public:UploadLayerPart",
    ]
    resources = ["${local.ecr_repository_arn}/frontend-web"]
  }

  statement {
    sid     = "ListApp"
    actions = ["s3:ListBucket"]
    resources = [
      "arn:aws:s3:::heliumedu.ci.frontend-app.static",
      "arn:aws:s3:::heliumedu.prod.frontend-app.static",
    ]
  }

  statement {
    sid     = "DeployApp"
    actions = ["s3:PutObject", "s3:DeleteObject", "s3:AbortMultipartUpload"]
    resources = [
      "arn:aws:s3:::heliumedu.ci.frontend-app.static/*",
      "arn:aws:s3:::heliumedu.prod.frontend-app.static/*",
    ]
  }
}

data "aws_iam_policy_document" "frontend_branches" {
  source_policy_documents = [data.aws_iam_policy_document.ecr_login.json]

  statement {
    sid       = "FindDistribution"
    actions   = ["cloudfront:ListDistributions"]
    resources = ["*"]
  }

  statement {
    sid       = "InvalidateDevDistribution"
    actions   = ["cloudfront:CreateInvalidation"]
    resources = ["arn:aws:cloudfront::${local.account_id}:distribution/*"]

    condition {
      test     = "StringEquals"
      variable = "aws:ResourceTag/Environment"
      values   = ["dev"]
    }
  }

  statement {
    sid       = "ListDevApp"
    actions   = ["s3:ListBucket"]
    resources = ["arn:aws:s3:::heliumedu.dev.frontend-app.static"]
  }

  statement {
    sid       = "DeployDevApp"
    actions   = ["s3:PutObject", "s3:DeleteObject", "s3:AbortMultipartUpload"]
    resources = ["arn:aws:s3:::heliumedu.dev.frontend-app.static/*"]
  }
}

data "aws_iam_policy_document" "www" {
  source_policy_documents = [data.aws_iam_policy_document.invalidate_cloudfront.json]

  statement {
    sid       = "ListSite"
    actions   = ["s3:ListBucket"]
    resources = ["arn:aws:s3:::heliumedu.www.static"]
  }

  statement {
    sid       = "DeploySite"
    actions   = ["s3:PutObject", "s3:DeleteObject", "s3:AbortMultipartUpload"]
    resources = ["arn:aws:s3:::heliumedu.www.static/*"]
  }

  statement {
    sid       = "FindRedirects"
    actions   = ["cloudfront:ListKeyValueStores"]
    resources = ["*"]
  }

  statement {
    sid = "SyncRedirects"
    actions = [
      "cloudfront-keyvaluestore:DescribeKeyValueStore",
      "cloudfront-keyvaluestore:ListKeys",
      "cloudfront-keyvaluestore:UpdateKeys",
    ]
    resources = ["arn:aws:cloudfront::${local.account_id}:key-value-store/*"]
  }
}

data "aws_iam_policy_document" "connector" {
  statement {
    sid       = "ListPackages"
    actions   = ["s3:ListBucket"]
    resources = [local.artifact_bucket]
  }

  statement {
    sid       = "PublishPackage"
    actions   = ["s3:PutObject", "s3:GetObject", "s3:AbortMultipartUpload"]
    resources = ["${local.artifact_bucket}/helium/connector/*"]
  }
}
