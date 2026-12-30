locals {
  connector_enabled = var.connector_version != null
  function_name     = "helium-${var.environment}-connector"
}

data "aws_caller_identity" "current" {}

data "aws_iam_policy_document" "connector_assume_role_policy" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      identifiers = ["lambda.amazonaws.com"]
      type        = "Service"
    }
  }
}

resource "aws_iam_role" "connector" {
  name = "${local.function_name}-role"

  assume_role_policy = data.aws_iam_policy_document.connector_assume_role_policy.json
}

resource "aws_cloudwatch_log_group" "connector" {
  name              = "/aws/lambda/${local.function_name}"
  retention_in_days = 30
}

data "aws_iam_policy_document" "connector_logs_policy_document" {
  statement {
    effect = "Allow"
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
    resources = ["${aws_cloudwatch_log_group.connector.arn}:*"]
  }
}

resource "aws_iam_role_policy" "connector_logs_policy" {
  name   = "${local.function_name}-logs-policy"
  role   = aws_iam_role.connector.id
  policy = data.aws_iam_policy_document.connector_logs_policy_document.json
}

# CloudFront sends this on every request, and the connector refuses requests without it, so the public function URL
# can't be used around CloudFront (origin access control can't sign POST bodies for a function URL)
resource "random_password" "connector_origin_secret" {
  length  = 48
  special = false
}

resource "aws_lambda_function" "connector" {
  count = local.connector_enabled ? 1 : 0

  function_name = local.function_name
  role          = aws_iam_role.connector.arn
  runtime       = "python3.13"
  architectures = ["arm64"]
  handler       = "helium_connector.lambda_handler.handler"
  s3_bucket     = "heliumedu"
  s3_key        = "helium/connector/connector-${var.connector_version}.zip"
  # CPU scales with memory; at 512 MB, loading the MCP SDK made cold starts ~2 s
  memory_size                    = 1024
  timeout                        = var.request_timeout_seconds
  reserved_concurrent_executions = var.max_concurrency

  environment {
    variables = merge(
      {
        HELIUM_API_URL       = "https://api.${var.route53_heliumedu_com_zone_name}"
        HELIUM_APP_URL       = "https://app.${var.route53_heliumedu_com_zone_name}"
        HELIUM_CONNECTOR_URL = "https://mcp.${var.route53_heliumedu_com_zone_name}"
        HELIUM_ORIGIN_SECRET = random_password.connector_origin_secret.result
        HELIUM_ENVIRONMENT   = var.environment
      },
      var.sentry_dsn != null ? { HELIUM_SENTRY_DSN = var.sentry_dsn } : {},
    )
  }

  tags = {
    Role = "connector"
  }

  depends_on = [aws_cloudwatch_log_group.connector, aws_iam_role_policy.connector_logs_policy]
}

resource "aws_lambda_function_url" "connector" {
  count = local.connector_enabled ? 1 : 0

  function_name      = aws_lambda_function.connector[0].function_name
  authorization_type = "NONE"
}

resource "aws_lambda_permission" "connector_url" {
  count = local.connector_enabled ? 1 : 0

  statement_id           = "FunctionURLAllowPublicAccess"
  action                 = "lambda:InvokeFunctionUrl"
  function_name          = aws_lambda_function.connector[0].function_name
  principal              = "*"
  function_url_auth_type = "NONE"
}

resource "aws_lambda_permission" "connector_invoke" {
  count = local.connector_enabled ? 1 : 0

  statement_id             = "FunctionURLInvokeAllowPublicAccess"
  action                   = "lambda:InvokeFunction"
  function_name            = aws_lambda_function.connector[0].function_name
  principal                = "*"
  invoked_via_function_url = true
}

data "aws_iam_policy_document" "connector_edge_assume_role_policy" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      identifiers = ["lambda.amazonaws.com", "edgelambda.amazonaws.com"]
      type        = "Service"
    }
  }
}

resource "aws_iam_role" "connector_edge" {
  name = "${local.function_name}-edge-role"

  assume_role_policy = data.aws_iam_policy_document.connector_edge_assume_role_policy.json
}

# Lambda@Edge logs to a group named for the function in whichever region served the request
data "aws_iam_policy_document" "connector_edge_logs_policy_document" {
  statement {
    effect = "Allow"
    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
    resources = ["arn:aws:logs:*:${data.aws_caller_identity.current.account_id}:log-group:/aws/lambda/us-east-1.${local.function_name}-restore-www-authenticate:*"]
  }
}

resource "aws_iam_role_policy" "connector_edge_logs_policy" {
  name   = "${local.function_name}-edge-logs-policy"
  role   = aws_iam_role.connector_edge.id
  policy = data.aws_iam_policy_document.connector_edge_logs_policy_document.json
}

data "archive_file" "restore_www_authenticate" {
  type        = "zip"
  source_file = "${path.module}/restore-www-authenticate.js"
  output_path = "${path.module}/build/restore-www-authenticate.zip"
}

resource "aws_lambda_function" "restore_www_authenticate" {
  count = local.connector_enabled ? 1 : 0

  function_name    = "${local.function_name}-restore-www-authenticate"
  role             = aws_iam_role.connector_edge.arn
  runtime          = "nodejs24.x"
  handler          = "restore-www-authenticate.handler"
  filename         = data.archive_file.restore_www_authenticate.output_path
  source_code_hash = data.archive_file.restore_www_authenticate.output_base64sha256
  publish          = true
}
