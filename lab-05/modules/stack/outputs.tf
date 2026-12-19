output "proxy" {
  description = "The name the front door routes to for this environment."
  value       = docker_container.proxy.name
}

output "backends" {
  description = "The application copies behind this environment's proxy."
  value       = docker_container.app[*].name
}