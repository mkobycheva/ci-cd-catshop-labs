#edge input params
variable "docker_host" {
  description = "Set by the pipeline as TF_VAR_docker_host."
  type = string
}

variable "port" {
  description = "The one host port this space was given (TF_VAR_port, from the pipeline)."
  type = number
}

variable "bind_ip" {
  description = "Where the port is bound (TF_VAR_bind_ip, 127.0.0.1 on the course box)."
  type = string
}

variable "envs" {
  description = "The environments the front door routes to. Their containers live in their own states."
  type = list(string)
  default = ["integration", "prod"]
}