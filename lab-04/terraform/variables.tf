variable "docker_host" {
  description = "Docker API of the course server (set by the workflow as TF_VAR_docker_host)"
  type = string
}

variable "port" {
  description = "Host port the proxy publishes on (given by the course)"
  type = number
}

variable "bind_ip" {
  description = "Host address the proxy binds to (given by the course)"
  type = string
}

variable "web_count" {
  description = "How many web copies behind the proxy"
  type = number
  default = 2
}