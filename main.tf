terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0.1"
    }
  }
}

provider "docker" {}

resource "docker_volume" "finpay_vol" {
  name = "finpay-vol-2500028"
}

resource "docker_image" "nginx" {
  name         = "nginx:alpine"
  keep_locally = false
}

resource "docker_container" "finpay_service" {
  name    = "finpay-service-2500028"
  image   = docker_image.nginx.image_id
  restart = "unless-stopped"

  ports {
    internal = 80
    external = 8086
  }

  volumes {
    volume_name    = docker_volume.finpay_vol.name
    container_path = "/usr/share/nginx/html"
  }
}
