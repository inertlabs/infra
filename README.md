<p align="center">
  <img src="https://www.heliumedu.com/img/helium-logo.png" alt="Helium" width="300" />
  <br />
  <img src="https://www.heliumedu.com/img/og-default.png" alt="Helium - Student Planner" width="800" />
</p>

---

[**Helium**](https://www.heliumedu.com) is a free, color-coded online student planner for classes, homework, grades, and notes.

<p align="center">
  <a href="https://apps.apple.com/us/app/helium-student-planner/id6758323154"><img src="https://www.heliumedu.com/img/ios-badge.png" alt="Download on the App Store" height="50" /></a>
  &nbsp;
  <a href="https://play.google.com/store/apps/details?id=com.heliumedu.heliumapp"><img src="https://www.heliumedu.com/img/play-badge.png" alt="Get it on Google Play" height="50" /></a>
</p>

<p align="center">
  <a href="https://www.patreon.com/alexdlaird/membership"><img src="https://www.heliumedu.com/img/support-patreon.png" alt="Support on Patreon" height="30" /></a>
</p>

---

# Helium Infrastructure

![Python Versions](https://img.shields.io/badge/python-%203.12%20-blue)
[![Build](https://img.shields.io/github/actions/workflow/status/inertlabs/infra/build.yml)](https://github.com/inertlabs/infra/actions/workflows/build.yml)
![GitHub License](https://img.shields.io/github/license/inertlabs/infra)

The deployment infrastructure for Helium - Student Planner, including Terraform, Docker orchestration for local development, and the build pipeline that publishes container images to [Helium's AWS ECR](https://gallery.ecr.aws/heliumedu/).

## Prerequisites

- Docker
- Python (>= 3.12)
- Terraform (>= 1.11)

## Getting Started

This repository contains everything that is necessary for deployment and local development, including setting up a
local machine to use [Docker](https://docs.docker.com/), and the [Terraform](https://developer.hashicorp.com/terraform) necessary to
provision environments.

## Development

### Initialize `dev-local` Environment in Terraform

For more information on setting up a minimal (but fully functional) `dev-local` environment, see
[the `dev-local` Terraform environment](https://github.com/inertlabs/infra/tree/main/terraform/environments/dev-local#readme).
This is not necessary to develop locally with Docker, but certain features (like emails and text messages)
will not be available without this.

### Docker Setup

Here is a minimal set of commands that will get a Docker environment setup locally.

```sh
git clone https://github.com/inertlabs/infra.git helium
cd helium
make
```

Done! The [`platform`](https://github.com/inertlabs/platform), [`frontend`](https://github.com/inertlabs/frontend),
[`www`](https://github.com/inertlabs/www) and [`connector`](https://github.com/inertlabs/connector) are now set up for you.

If `dev-local` was not provisioned, you'll want to set `PROJECT_DISABLE_EMAILS=True` in [`platforms'`s `.env` file](https://github.com/inertlabs/platform/blob/main/.env.docker.example).
Helium is now accessible at http://localhost:8080, and you should be able to register for an account. Or have a look at
[the `platform`'s README](https://github.com/inertlabs/platform?tab=readme-ov-file#docker-setup)
for steps to create a superuser with access to [the admin site](http://localhost:8000/admin).

In the future, this local Docker environment can quickly be brought up again simply by running:

```
make start
```

#### Image Architecture

By default, deployable Docker images will be built for `linux/arm64`. To build native images on an `x86` architecture
instead, set `PLATFORM=amd64`.

### Initialize `prod`-like Environment in Terraform

For more information on deploying a hosted, fully functional `prod`-like environment, see
[the `prod` Terraform environment](https://github.com/inertlabs/infra/tree/main/terraform/environments/prod#readme).

## Self-Hosting

Helium can run on your own domain (for example, a school's), but each part takes a different amount of work:

- **Infrastructure**: fork this repo. The Terraform is written for Helium's own domains, so its modules and `prod`'s
  `main.tf` hard-code `heliumedu` in Route 53 zones, certificates, CloudFront, SES, S3 bucket names, and the
  CloudWatch alarm email, and each environment's `backend.tf` uses Helium's Terraform state bucket. Replace
  those, then pass the `platform`'s Self-Hosting variables to the containers
  (`terraform/modules/environment/ecs`). Push the `platform` images to your own ECR (or point the task definitions
  at [Helium's public ones](https://gallery.ecr.aws/heliumedu/)).
- **Backend**: configured with environment variables, no code changes. See [the `platform`'s
  Self-Hosting section](https://github.com/inertlabs/platform#self-hosting).
- **Web app**: one build variable pointing it at your `platform`. See
  [the `frontend`'s README](https://github.com/inertlabs/frontend#building-against-your-own-platform).
- **Mobile apps**: Helium's published apps only talk to Helium's servers, so mobile on your own `platform` means
  publishing your own apps. See [the `frontend`'s README](https://github.com/inertlabs/frontend#building-against-your-own-platform).
