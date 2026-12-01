terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {
  host = "npipe:////./pipe/docker_engine"
}

resource "docker_network" "pa3_net" {
  name = "pa3-net"
}

resource "docker_volume" "pa3_out" {
  name = "pa3-out"
}

resource "docker_container" "pa3_app" {
  name  = "pa3-app"
  image = "net2008-pa3:1.0"

  must_run = false

  command = [
    "/data/access.log",
    "/out"
  ]

  networks_advanced {
    name = docker_network.pa3_net.name
  }

  volumes {
    volume_name    = docker_volume.pa3_out.name
    container_path = "/out"
  }

  volumes {
    host_path      = "${path.cwd}/../data"
    container_path = "/data"
    read_only      = true
  }

  labels {
    label = "owner"
    value = var.student_id_last4
  }
}

resource "docker_container" "pa3_report" {
  name  = "pa3-report"
  image = "debian:bookworm-slim"

  command = ["sleep", "infinity"]

  networks_advanced {
    name = docker_network.pa3_net.name
  }

  volumes {
    volume_name    = docker_volume.pa3_out.name
    container_path = "/out"
  }

  ports {
    internal = 80
    external = var.report_port
  }

  labels {
    label = "owner"
    value = var.student_id_last4
  }
}