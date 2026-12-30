# Altissimo - Google Cloud Build v2 Connection (Terraform Module)

[![Validate](https://github.com/altissimo-hq/terraform-google-cloudbuildv2-connection/actions/workflows/validate.yaml/badge.svg)](https://github.com/altissimo-hq/terraform-google-cloudbuildv2-connection/actions/workflows/validate.yaml)
[![Terraform Registry](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fregistry.terraform.io%2Fv1%2Fmodules%2Faltissimo-hq%2Fcloudbuildv2-connection%2Fgoogle&query=%24.version&label=Terraform%20Registry&prefix=v&logo=terraform&logoColor=white&color=7B42BC)](https://registry.terraform.io/modules/altissimo-hq/cloudbuildv2-connection/google/latest)
[![Downloads](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fregistry.terraform.io%2Fv1%2Fmodules%2Faltissimo-hq%2Fcloudbuildv2-connection%2Fgoogle&query=%24.downloads&label=downloads&color=blue)](https://registry.terraform.io/modules/altissimo-hq/cloudbuildv2-connection/google/latest)
[![Terraform >=1.3](https://img.shields.io/badge/Terraform-%3E%3D1.3-844FBA?logo=terraform&logoColor=white)](https://github.com/altissimo-hq/terraform-google-cloudbuildv2-connection/blob/main/main.tf)
[![Google Provider >=6.0](https://img.shields.io/badge/google-%3E%3D6.0-4285F4?logo=googlecloud&logoColor=white)](https://registry.terraform.io/providers/hashicorp/google/latest)
[![Agent Skill](https://img.shields.io/badge/Agent_Skill-altissimo--hq%2Fagent--skills-0A7EA4)](https://github.com/altissimo-hq/agent-skills)
[![License](https://img.shields.io/github/license/altissimo-hq/terraform-google-cloudbuildv2-connection)](https://github.com/altissimo-hq/terraform-google-cloudbuildv2-connection/blob/main/LICENSE)

Creates a [Cloud Build repositories (2nd gen)](https://cloud.google.com/build/docs/repositories)
connection to a GitHub user or organization, and a linked repository for each
repository you list. Cloud Build triggers use those repositories through their
`repository_event_config`.

Published on the Terraform Registry as
[`altissimo-hq/cloudbuildv2-connection/google`](https://registry.terraform.io/modules/altissimo-hq/cloudbuildv2-connection/google).

## Which to use: this module or developer-connect

Google supports both Cloud Build repositories (2nd gen) and
[Developer Connect](https://cloud.google.com/developer-connect/docs/overview)
for connecting repositories to Cloud Build. Only 1st gen is legacy.

* **This module (2nd gen)** is the one to use for manual, Pub/Sub or webhook
  triggers on a connected repository, which Developer Connect repositories
  don't support.
* **[`altissimo-hq/developer-connect/google`](https://registry.terraform.io/modules/altissimo-hq/developer-connect/google)**
  makes connections that Firebase App Hosting can use as well as Cloud Build.
  It's what Altissimo uses for new setups.

Both modules connect GitHub only, and both are maintained. The two use different GitHub Apps, so installing one
doesn't install the other.

## Before the first apply

Two things have to exist before this module can create a working connection.
Without them the connection stops at `PENDING_INSTALL_APP` or
`PENDING_USER_OAUTH`, and finishing it in the console makes Google create its
own token secret in the project.

1. **The Cloud Build GitHub App, installed once per GitHub account or org.**
   An owner of the account or org installs
   [Google Cloud Build](https://github.com/apps/google-cloud-build) in the
   browser and gives it access to the repositories Cloud Build should see. This
   is the only manual step, and it is done once per account or org, not per
   project. Pass the installation ID as `github_app_installation_id`: open
   `https://github.com/settings/installations` (personal account) or
   `https://github.com/organizations/<org>/settings/installations` (org), click
   **Configure** next to Google Cloud Build, and take the number at the end of
   the URL.

2. **A classic personal access token in Secret Manager.** Google's docs list
   the `repo` and `read:user` scopes, plus `read:org` when the app is
   installed on an org. Fine-grained tokens aren't supported. The connection
   acts as whoever owns the token, so use a dedicated machine user if you can.
   The token is stored in the secret named by `oauth_token_secret` (default
   `github-token`) in `secret_project` (default: `project`).
   - With `create_secret = true` the module creates the empty secret and grants
     the Cloud Build service agent access to it. Add the token as a secret
     version yourself, out of band, so it never enters Terraform state. The
     connection completes once the token is there.
   - With `create_secret = false` (the default) the secret must already exist,
     and you grant `roles/secretmanager.secretAccessor` on it to
     `service-<PROJECT_NUMBER>@gcp-sa-cloudbuild.iam.gserviceaccount.com`.

With both in place, `terraform apply` creates the connection and its
repositories with no browser step and no Google-made secret.

## Usage

```hcl
module "cloudbuild_github" {
  source  = "altissimo-hq/cloudbuildv2-connection/google"
  version = "~> 1.1"

  project                    = "my-project"
  region                     = "us-central1"
  github_login               = "my-org"
  github_app_installation_id = 12345678

  repositories = ["my-repo"]
}

resource "google_cloudbuild_trigger" "deploy" {
  project         = "my-project"
  location        = "us-central1"
  name            = "deploy"
  service_account = google_service_account.cloudbuild.id
  filename        = "cloudbuild.yaml"

  repository_event_config {
    repository = module.cloudbuild_github.repository_ids["my-repo"]
    push {
      branch = "^main$"
    }
  }
}
```

`region` defaults to the google provider's region; one of the two must be set,
because connections are regional. A trigger must be in the same region as the
connection.

## Switching to Developer Connect

To move a project from this module to `developer-connect`: install the
Developer Connect GitHub App on the account or org (once), add the
`developer-connect` module next to this one, point each `google_cloudbuild_trigger`
at a Developer Connect git repository link with `developer_connect_event_config`,
and remove this module once the new triggers have built. The steps are in the
[developer-connect README](https://github.com/altissimo-hq/terraform-google-developer-connect#readme).
