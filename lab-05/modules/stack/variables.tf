variable "env" {
  description = "integration or prod. Decides every name, the route and APP_ENV."
  type        = string
}

variable "image" {
  description = "The image to run, pinned by digest: ghcr.io/owner/name@sha256:..."
  type        = string

  validation {
    condition     = can(regex("@sha256:[0-9a-f]{64}$", var.image))
    error_message = "Pin the image by digest. A tag is a pointer somebody can move, and then prod is not what integration ran."
  }
}

variable "edge_network" {
  description = "The front door's network, created by lab-05/edge in its own state."
  type        = string
}

variable "replicas" {
  description = "How many copies of the application sit behind this environment's proxy."
  type        = number
  default     = 2
}

variable "db_password" {
  description = "From this environment's DB_PASSWORD secret. Never typed into a file."
  type        = string
  sensitive   = true
}

variable "app_secret" {
  description = "From this environment's APP_SECRET secret."
  type        = string
  sensitive   = true
}

variable "cat_greeting" {
  description = "From this environment's CAT_GREETING variable. Not secret."
  type        = string
}