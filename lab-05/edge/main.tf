terraform { #terraform settings
  required_version = ">= 1.6"

  required_providers { #docker settings
    docker = {
      source  = "kreuzwerker/docker" 
      version = "~> 3.0"
    }
  }

  backend "http" { #where to store state
    lock_method    = "POST"
    unlock_method  = "DELETE"
    retry_wait_min = 5
  }
}

provider "docker" { #provider settings
  host = var.docker_host
}

resource "docker_network" "edge" { #virtual network
  name = "edge-net"
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

resource "docker_container" "edge" {
  name  = "edge"
  image = docker_image.nginx.image_id

  networks_advanced {
    name = docker_network.edge.name
  }

  ports { #connecting container to the port
    internal = 80
    external = var.port
    ip       = var.bind_ip
  }

  upload {
    file    = "/etc/nginx/conf.d/default.conf"
    content = templatefile("${path.module}/nginx.conf.tftpl", { envs = var.envs })
  }

  restart = "unless-stopped"
}