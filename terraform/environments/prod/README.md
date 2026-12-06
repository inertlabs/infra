## Initializing a new Environment

The following services are setup in a `prod`-like environment:

- [AWS](https://aws.amazon.com/) - hosting infrastructure, attachments, and emails
- [DataDog](https://www.datadoghq.com/) - (optional, infrastructure monitoring)
- [Firebase](https://firebase.google.com/) - (optional, Google, Apple, and Microsoft sign-in and push notifications)
- [Sentry](https://sentry.io/) - (optional, real-time error logging and tracking)

### Initializing a Terraform Workspace

Each environment's `backend.tf` names Helium's [Terraform Cloud](https://app.terraform.io/app) organization. If
you're deploying your own copy, change `organization` there to your own first.

To initialize a Terraform Workspace for the first time, execute:

```
terraform init
```

Once the Workspace is initialized in Terraform, its settings can be configured in [the Terraform UI](https://app.terraform.io/app). Change the Terraform Working Directory to the relative path in this repo (e.g. for `prod`, it needs to be `/terraform/environments/prod`).

The following Terraform Workspace variables must be defined:

  - `AWS_ACCESS_KEY_ID`
  - `AWS_SECRET_ACCESS_KEY`
  - `DD_API_KEY` (the DataDog API key, leave blank to disable)
  - `FIREBASE_PROJECT_ID`, `FIREBASE_PRIVATE_KEY_ID`, `FIREBASE_PRIVATE_KEY`, `FIREBASE_CLIENT_EMAIL`,
    `FIREBASE_CLIENT_ID`, `FIREBASE_CLIENT_X509_CERT_URL` (the Firebase service account, leave blank to disable)

These may also be defined:

  - `PLATFORM_SENTRY_DSN`, `CONNECTOR_SENTRY_DSN` (the platform's and the connector's Sentry DSNs)
  - `JSM_API_TOKEN` (the Jira Service Management token, for the support contact form)
  - `APPLE_SIGN_IN_PRIVATE_KEY`, `OAUTH_TOKEN_ENCRYPTION_KEY` (the Sign in with Apple `.p8` key and a Fernet key, to
    revoke Apple sign-ins when accounts are deleted)
  - `GA4_MEASUREMENT_ID`, `GA4_API_SECRET` (the backend Google Analytics measurement ID and API secret)

Once all of the above is configured, you can trigger Terraform to provision the new environment by executing:

```
terraform apply
```
