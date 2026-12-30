<!-- BEGIN_TF_DOCS -->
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

## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.3 |
| <a name="requirement_google"></a> [google](#requirement\_google) | >= 6.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_google"></a> [google](#provider\_google) | >= 6.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [google_cloudbuildv2_connection.github](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/cloudbuildv2_connection) | resource |
| [google_cloudbuildv2_repository.repositories](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/cloudbuildv2_repository) | resource |
| [google_secret_manager_secret.github_auth_token](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/secret_manager_secret) | resource |
| [google_secret_manager_secret_iam_member.clouduild_github_auth_token](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/secret_manager_secret_iam_member) | resource |
| [google_client_config.current](https://registry.terraform.io/providers/hashicorp/google/latest/docs/data-sources/client_config) | data source |
| [google_project.project](https://registry.terraform.io/providers/hashicorp/google/latest/docs/data-sources/project) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_github_app_installation_id"></a> [github\_app\_installation\_id](#input\_github\_app\_installation\_id) | Installation ID for the Cloud Build GitHub App<br/><br/>For personal accounts, go to https://github.com/settings/installations<br/>and click on the Cloud Build app. Retrieve the installation ID from the URL.<br/><br/>For organization accounts, go to<br/>https://github.com/organizations/[ORGANIZATION]/settings/installations<br/>and click on the Cloud Build app. Retrieve the installation ID from the URL. | `number` | n/a | yes |
| <a name="input_github_login"></a> [github\_login](#input\_github\_login) | GitHub login of the user or organization that owns the repositories (the repositories are https://github.com/<github\_login>/<name>) | `string` | n/a | yes |
| <a name="input_project"></a> [project](#input\_project) | Google Project ID in which to create the Cloud Build resources | `string` | n/a | yes |
| <a name="input_create_secret"></a> [create\_secret](#input\_create\_secret) | Whether to create the GitHub OAuth Token Secret | `bool` | `false` | no |
| <a name="input_github_connection_name"></a> [github\_connection\_name](#input\_github\_connection\_name) | Name of the Cloud Build v2 Connection to GitHub | `string` | `"github"` | no |
| <a name="input_oauth_token_secret"></a> [oauth\_token\_secret](#input\_oauth\_token\_secret) | Name of the GitHub OAuth Token Secret | `string` | `"github-token"` | no |
| <a name="input_oauth_token_secret_version"></a> [oauth\_token\_secret\_version](#input\_oauth\_token\_secret\_version) | Secret Version ID of the GitHub OAuth Token | `string` | `"latest"` | no |
| <a name="input_region"></a> [region](#input\_region) | Region of the Cloud Build v2 Connection to GitHub (e.g. us-central1). Defaults to the google provider's region; one of the two must be set. | `string` | `null` | no |
| <a name="input_repositories"></a> [repositories](#input\_repositories) | List of GitHub repositories to create Cloud Build v2 Repositories for | `list(string)` | `[]` | no |
| <a name="input_secret_labels"></a> [secret\_labels](#input\_secret\_labels) | Optional labels to merge onto the Secret Manager secret created when create\_secret is true (overrides the module's default labels on matching keys) | `map(string)` | `{}` | no |
| <a name="input_secret_project"></a> [secret\_project](#input\_secret\_project) | Google Project ID in which the GitHub OAuth Token Secret is stored | `string` | `null` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_connection_id"></a> [connection\_id](#output\_connection\_id) | Cloud Build v2 connection name (short ID) |
| <a name="output_connection_name"></a> [connection\_name](#output\_connection\_name) | Full resource name of the Cloud Build v2 connection |
| <a name="output_oauth_token_secret_version"></a> [oauth\_token\_secret\_version](#output\_oauth\_token\_secret\_version) | Secret Version ID of the GitHub OAuth Token |
| <a name="output_repository_ids"></a> [repository\_ids](#output\_repository\_ids) | Map of Cloud Build v2 Repositories |
| <a name="output_service_agent_email"></a> [service\_agent\_email](#output\_service\_agent\_email) | Email of the Cloud Build service agent, which needs secretAccessor on the token secret |
<!-- END_TF_DOCS -->

## Using this module with an AI agent

Altissimo publishes an [agent skill](https://github.com/altissimo-hq/agent-skills) for its
Terraform modules. It teaches AI coding agents how this module behaves, what to check
before an apply, how to upgrade it, and how to report a problem.

- **Claude Code:** `/plugin marketplace add altissimo-hq/agent-skills`, then
  `/plugin install terraform-modules@altissimo-skills`
- **Codex:** `codex plugin marketplace add https://github.com/altissimo-hq/agent-skills.git`,
  then `codex plugin add terraform-modules@altissimo-skills`
- **Other agents:** see the [agent-skills README](https://github.com/altissimo-hq/agent-skills#readme).
