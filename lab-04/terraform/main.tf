terraform {
  required_version = ">= 1.6" #pinning tf version
  required_providers { # pinning providers versions
    docker = {
      source  = "kreuzwerker/docker" #container creator
      version = "~> 3.0"
    }
    random = {
      source  = "hashicorp/random" #random values (password) generator
      version = "~> 3.6"
    }
  }
}

provider "docker" { #where to connect
  host = var.docker_host #docker address on course server, comes from workflow variable
}

resource "random_password" "db" { #generating a password
  length = 24
  special = false
}

resource "docker_network" "net" { #creating a virtual network
  name = "catshop-net"
}

resource "docker_volume" "db" { #database that survives reboot
  name = "catshop-db"
}

resource "docker_image" "postgres" { #downloading an image for db
  name = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_image" "nginx" { #downloading an image for web-server
  name = "nginx:1.27-alpine"
  keep_locally = true
}

# database is reachable only by name inside the network - no ports
resource "docker_container" "db" {
  name  = "db"
  image = docker_image.postgres.image_id
  env = [
    "POSTGRES_USER=catshop",
    "POSTGRES_DB=catshop",
    "POSTGRES_PASSWORD=${random_password.db.result}",
  ]
  networks_advanced {
    name = docker_network.net.name
  }
  volumes {
    volume_name    = docker_volume.db.name
    container_path = "/var/lib/postgresql/data"
  }
}

# web copies - 2 for security
resource "docker_container" "web" {
  count    = var.web_count
  name     = "web-${count.index}"
  hostname = "web-${count.index}"
  image    = docker_image.nginx.image_id
  networks_advanced {
    name = docker_network.net.name
  }
  upload {
    content = file("${path.module}/web.conf")
    file    = "/etc/nginx/conf.d/default.conf"
  }
}

# reverse proxy (& load balancer): the only container with a ports block
resource "docker_container" "proxy" {
  name  = "proxy"
  image = docker_image.nginx.image_id
  networks_advanced {
    name = docker_network.net.name
  }
  ports {
    internal = 80
    external = var.port
    ip       = var.bind_ip
  }
  upload {
    content = templatefile("${path.module}/nginx.conf.tftpl", {
      web_names = docker_container.web[*].name
    })
    file = "/etc/nginx/conf.d/default.conf"
  }
}