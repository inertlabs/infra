## Initializing a new Environment

The following services are setup in a `prod`-like environment:

- [AWS](https://aws.amazon.com/) - hosting infrastructure, attachments, and emails
- [DataDog](https://www.datadoghq.com/) - (optional, infrastructure monitoring)
- [Firebase](https://firebase.google.com/) - (optional, Google, Apple, and Microsoft sign-in and push notifications)
- [Sentry](https://sentry.io/) - (optional, real-time error logging and tracking)

### Initializing Terraform

Each environment keeps its state in the S3 bucket named in its `backend.tf`, created once with
[`bin/create-terraform-state-bucket.sh`](../../../bin/create-terraform-state-bucket.sh). If you're deploying your own
copy, change `bucket` there to your own (and `BUCKET` when running the script) first.

[The Deploy workflow](../../../.github/workflows/deploy.yml) plans an environment on every pull request and push
that changes it, and applies once the environment's GitHub Environment approves it (a release deploy applies without
approval: a deploy commit or dispatch by the GitHub App named in the organization variable `RELEASE_BOT`; leave it
unset to approve every apply). The `global` and `prod` GitHub Environments need a required reviewer, or the workflow
applies them unapproved; `dev` and `dev-local` have none, so they apply on their own. Its logs show only each resource's
address and action, since the repo is public.

The workflow passes these from the repo's (or organization's) GitHub secrets:

  - `AWS_ACCOUNT_ID`
  - `PROJECT_DATADOG_API_KEY` (the DataDog API key, as `DD_API_KEY`)
  - `FIREBASE_PROJECT_ID`, `FIREBASE_PRIVATE_KEY_ID`, `FIREBASE_PRIVATE_KEY`, `FIREBASE_CLIENT_EMAIL`,
    `FIREBASE_CLIENT_ID`, `FIREBASE_CLIENT_X509_CERT_URL` (the Firebase service account, leave unset to disable)

These may also be defined:

  - `PLATFORM_SENTRY_DSN`, `CONNECTOR_SENTRY_DSN` (the platform's and the connector's Sentry DSNs)
  - `JSM_API_TOKEN` (the Jira Service Management token, for the support contact form)
  - `APPLE_SIGN_IN_PRIVATE_KEY`, `OAUTH_TOKEN_ENCRYPTION_KEY` (the Sign in with Apple `.p8` key and a Fernet key, to
    revoke Apple sign-ins when accounts are deleted)
  - `GA4_MEASUREMENT_ID`, `GA4_API_SECRET` (the backend Google Analytics measurement ID and API secret)

`dev` reads the Firebase and optional secrets with a `DEV_` prefix (`DEV_FIREBASE_PROJECT_ID`, ...), and runs only
while the organization variable `DEV_ENV_ENABLED` is `true`.

The workflow signs in to AWS with roles the `global` environment creates, so apply `global` locally first. If you're
deploying your own copy, change the repo subjects in
[`modules/global/github/main.tf`](../../modules/global/github/main.tf) to your own.

Once all of the above is configured, run the Deploy workflow for the environment from the Actions tab, or locally,
with the same values exported as `TF_VAR_<Terraform variable name>` (AWS credentials as `AWS_*`):

```
terraform init
terraform apply
```
