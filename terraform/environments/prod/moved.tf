moved {
  from = module.connector.aws_iam_role.connector
  to   = module.lambda.aws_iam_role.connector
}

moved {
  from = module.connector.aws_cloudwatch_log_group.connector
  to   = module.lambda.aws_cloudwatch_log_group.connector
}

moved {
  from = module.connector.aws_iam_role_policy.connector_logs_policy
  to   = module.lambda.aws_iam_role_policy.connector_logs_policy
}

moved {
  from = module.connector.random_password.connector_origin_secret
  to   = module.lambda.random_password.connector_origin_secret
}

moved {
  from = module.connector.aws_lambda_function.connector
  to   = module.lambda.aws_lambda_function.connector
}

moved {
  from = module.connector.aws_lambda_function_url.connector
  to   = module.lambda.aws_lambda_function_url.connector
}

moved {
  from = module.connector.aws_lambda_permission.connector_url
  to   = module.lambda.aws_lambda_permission.connector_url
}

moved {
  from = module.connector.aws_lambda_permission.connector_invoke
  to   = module.lambda.aws_lambda_permission.connector_invoke
}

moved {
  from = module.connector.aws_iam_role.connector_edge
  to   = module.lambda.aws_iam_role.connector_edge
}

moved {
  from = module.connector.aws_iam_role_policy.connector_edge_logs_policy
  to   = module.lambda.aws_iam_role_policy.connector_edge_logs_policy
}

moved {
  from = module.connector.aws_lambda_function.restore_www_authenticate
  to   = module.lambda.aws_lambda_function.restore_www_authenticate
}

moved {
  from = module.connector.aws_cloudfront_distribution.mcp_heliumedu_com
  to   = module.cloudfront.aws_cloudfront_distribution.mcp_heliumedu_com
}

moved {
  from = module.connector.aws_route53_record.mcp_heliumedu_com
  to   = module.cloudfront.aws_route53_record.mcp_heliumedu_com
}

moved {
  from = module.email.aws_route53_record.heliumedu_com_inbound_mx
  to   = module.route53.aws_route53_record.heliumedu_com_inbound_mx
}

moved {
  from = module.email.aws_route53_record.heliumedu_com_spf
  to   = module.route53.aws_route53_record.heliumedu_com_spf
}

moved {
  from = module.email.aws_route53_record.heliumedu_com_dkim
  to   = module.route53.aws_route53_record.heliumedu_com_dkim
}
