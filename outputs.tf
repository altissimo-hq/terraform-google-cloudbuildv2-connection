output "connection_id" {
  description = "Cloud Build v2 connection name (short ID)"
  value       = google_cloudbuildv2_connection.github.name
}

output "connection_name" {
  description = "Full resource name of the Cloud Build v2 connection"
  value       = google_cloudbuildv2_connection.github.id
}

output "oauth_token_secret_version" {
  description = "Secret Version ID of the GitHub OAuth Token"
  value       = local.oauth_token_secret_version
}

output "repository_ids" {
  description = "Map of Cloud Build v2 Repositories"
  value       = { for repo in google_cloudbuildv2_repository.repositories : repo.name => repo.id }
}

output "service_agent_email" {
  description = "Email of the Cloud Build service agent, which needs secretAccessor on the token secret"
  value       = "service-${data.google_project.project.number}@gcp-sa-cloudbuild.iam.gserviceaccount.com"
}
