# Create a Cloud Build v2 Connection to GitHub using a Token from Secret Manager
resource "google_cloudbuildv2_connection" "github" {
  provider = google-beta
  project  = var.project
  location = local.region
  name     = var.github_connection_name

  github_config {
    app_installation_id = var.github_app_installation_id
    authorizer_credential {
      oauth_token_secret_version = local.oauth_token_secret_version
    }
  }

  lifecycle {
    precondition {
      condition     = local.region != null
      error_message = "Set region, or a region on the google provider: Cloud Build connections are regional."
    }
  }

  # The secret is referenced by name, so Terraform can't see that the
  # connection needs the service agent's access to it first.
  depends_on = [
    google_secret_manager_secret_iam_member.clouduild_github_auth_token,
  ]
}
