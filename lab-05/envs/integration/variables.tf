variable "docker_host" {
  description = "Set by the pipeline as TF_VAR_docker_host."
  type = string
}

variable "image" {
  description = "Handed in by the pipeline, by digest. The same digest reaches both environments."
  type = string
}

variable "edge_network" {
  description = "The front door's network, created by lab-05/edge."
  type = string
  default = "edge-net"
}

variable "db_password" {
  description = "This environment's DB_PASSWORD secret, as TF_VAR_db_password."
  type = string
  sensitive = true
}

variable "app_secret" {
  description = "This environment's APP_SECRET secret, as TF_VAR_app_secret."
  type = string
  sensitive = true
}

variable "cat_greeting" {
  description = "This environment's CAT_GREETING variable, as TF_VAR_cat_greeting."
  type = string
}