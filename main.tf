terraform {
  required_version = ">= 1.11"
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

resource "docker_network" "reseau_interne" {
  name = "reseau_clinique_secu"
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

resource "docker_container" "serveur_web" {
  name      = "portail_secu"
  image     = docker_image.nginx.image_id
  read_only = true

  security_opts = ["no-new-privileges:true"]

  capabilities {
    drop = ["ALL"]
    add  = ["CHOWN", "SETGID", "SETUID", "NET_BIND_SERVICE"]
  }

  tmpfs = {
    "/var/cache/nginx" = "rw,noexec,nosuid,size=10m"
    "/var/run"         = "rw,noexec,nosuid,size=1m"
  }

  networks_advanced {
    name = docker_network.reseau_interne.name
  }

  ports {
    internal = 80
    external = 8085
    ip       = "127.0.0.1"
  }
}

output "url_locale" {
  value = "http://127.0.0.1:8085"
}
