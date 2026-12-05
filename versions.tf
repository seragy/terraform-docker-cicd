terraform {
  required_version = "~> 1.14.0"
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "= 4.7.0"
    }
  }
}

# Uses DOCKER_HOST, or /var/run/docker.sock on Linux.
provider "docker" {}
