resource "docker_network" "app" {
  name = "iac-validation"
}

# scripts/build.sh builds this customized image before Terraform runs.
resource "docker_image" "web" {
  name         = "iac-validation-web:local"
  keep_locally = true
}

resource "docker_image" "client" {
  name         = "alpine:3.22"
  keep_locally = true
}

resource "docker_container" "web" {
  name  = "web"
  image = docker_image.web.image_id

  networks_advanced {
    name = docker_network.app.name
  }

  ports {
    internal = 80
    external = 8080
    ip       = "127.0.0.1"
  }

  volumes {
    host_path      = abspath("${path.module}/web/index.html")
    container_path = "/usr/share/nginx/html/index.html"
    read_only      = true
  }
}

resource "docker_container" "client" {
  name    = "test-client"
  image   = docker_image.client.image_id
  command = ["sleep", "infinity"]

  networks_advanced {
    name = docker_network.app.name
  }
}
