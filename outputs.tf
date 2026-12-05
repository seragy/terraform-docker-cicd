output "application_url" {
  value = "http://127.0.0.1:8080"
}

output "network_name" {
  value = docker_network.app.name
}
