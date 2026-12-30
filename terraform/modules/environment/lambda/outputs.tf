output "connector_enabled" {
  value = local.connector_enabled
}

output "connector_function_url" {
  value = local.connector_enabled ? aws_lambda_function_url.connector[0].function_url : null
}

output "connector_origin_secret" {
  value     = random_password.connector_origin_secret.result
  sensitive = true
}

output "restore_www_authenticate_lambda_arn" {
  value = local.connector_enabled ? aws_lambda_function.restore_www_authenticate[0].qualified_arn : null
}
