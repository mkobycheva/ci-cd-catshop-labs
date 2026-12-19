terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

locals {
  prefix = var.env
}

resource "docker_network" "env" {
  name = "${local.prefix}-net"
}

resource "docker_volume" "db" {
  name = "${local.prefix}-pgdata"
}

resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

resource "docker_image" "app" {
  name         = var.image
  keep_locally = true
}

resource "docker_container" "db" {
  name  = "${local.prefix}-db"
  image = docker_image.postgres.image_id

  networks_advanced {
    name = docker_network.env.name
  }

  env = [
    "POSTGRES_USER=catshop",
    "POSTGRES_DB=catshop",
    "POSTGRES_PASSWORD=${var.db_password}",
  ]

  volumes {
    volume_name    = docker_volume.db.name
    container_path = "/var/lib/postgresql/data"
  }

  restart = "unless-stopped"
}

resource "docker_container" "app" {
  count = var.replicas

  name     = "${local.prefix}-app-${count.index}"
  hostname = "${local.prefix}-app-${count.index}"
  image    = docker_image.app.image_id

  networks_advanced {
    name = docker_network.env.name
  }

  env = [
    "APP_ENV=${var.env}",
    "CAT_GREETING=${var.cat_greeting}",
    "APP_SECRET=${var.app_secret}",
    "DATABASE_URL=postgresql://catshop:${var.db_password}@${docker_container.db.name}:5432/catshop",
    "IMAGE_DIGEST=${var.image}",
    "INSTANCE_ID=${local.prefix}-app-${count.index}",
    "PORT=8080",
  ]

  restart = "unless-stopped"
}

resource "docker_container" "proxy" {
  name  = "${local.prefix}-proxy"
  image = docker_image.nginx.image_id

  networks_advanced {
    name = docker_network.env.name
  }

  networks_advanced {
    name = var.edge_network
  }

  upload {
    file = "/etc/nginx/conf.d/default.conf"
    content = templatefile("${path.module}/nginx.conf.tftpl", {
      backends = docker_container.app[*].name
    })
  }

  restart = "unless-stopped"
}