# Altissimo - Google Cloud Build v2 Connection (Terraform Module)

> **Deprecated:** Cloud Build v2 connections are the older generation of GitHub
> integration for Cloud Build and don't reliably post build statuses back to
> GitHub PRs. New connections should use
> [`altissimo-hq/terraform-google-developer-connect`](https://github.com/altissimo-hq/terraform-google-developer-connect)
> instead. This module is kept for existing consumers and will not receive new
> features.

The repo contains a terraform module for creating a Google Cloud Build v2 Connection to a GitHub repository.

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

   This is a different app from the Developer Connect app that
   `terraform-google-developer-connect` uses; installing one doesn't install
   the other.

2. **A classic personal access token in Secret Manager.** Google's docs list
   the `repo` and `read:user` scopes, plus `read:org` when the app is
   installed on an org. Fine-grained tokens aren't supported. The token is
   stored in the secret named by `oauth_token_secret` (default `github-token`)
   in `secret_project` (default: `project`).
   - With `create_secret = true` the module creates the empty secret and grants
     the Cloud Build service agent access to it. Add the token as a secret
     version yourself before the connection can complete.
   - With `create_secret = false` (the default) the secret must already exist,
     and you grant `roles/secretmanager.secretAccessor` on it to
     `service-<PROJECT_NUMBER>@gcp-sa-cloudbuild.iam.gserviceaccount.com`.

With both in place, `terraform apply` creates the connection and its
repositories with no browser step and no Google-made secret.

## Moving to Developer Connect

To move a project from this module to `terraform-google-developer-connect`:
install the Developer Connect GitHub App on the account or org (once), add the
`developer-connect` module next to this one, point each `google_cloudbuild_trigger`
at a Developer Connect git repository link with `developer_connect_event_config`,
and remove this module once the new triggers have built. The steps are in the
[developer-connect README](https://github.com/altissimo-hq/terraform-google-developer-connect#readme).
