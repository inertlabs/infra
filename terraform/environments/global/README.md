## The `global` Environment

This environment sets up resources that have no environment counterpart - either shared across all environments (monitoring) or singular in nature (the marketing site).

- [DataDog](https://www.datadoghq.com/) - infrastructure monitoring (optional)
- [GitHub Actions](https://docs.github.com/en/actions) - the AWS roles Helium's workflows sign in with
- Marketing site (`landing.heliumedu.com`) - S3, CloudFront, ACM, Route 53. Source: [inertlabs/www](https://github.com/inertlabs/www)

### Initializing Terraform

This environment should be initialized alongside (at least) a `prod`-like environment. See [the README under `prod`](https://github.com/inertlabs/infra/tree/main/terraform/environments/prod#readme) for instructions on setting up Terraform environments.

The Deploy workflow passes these from GitHub secrets:

  - `AWS_ACCOUNT_ID`
  - `PROJECT_DATADOG_API_KEY` (the DataDog API key, as `DD_API_KEY`)
  - `DD_APP_KEY` (the DataDog Application key with permissions for Dashboards and Monitors)
  - `PERSONAL_ACCESS_TOKEN` (a fine-grained GitHub token with Actions write access to inertlabs repositories, as
    `GITHUB_PAT`, for the synthetic tests that trigger GitHub workflows)
