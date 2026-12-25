variable "project" {
  description = "Prefix for resource names. Lowercase, because S3 requires it."
  type        = string
  default     = "bonn-access"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{2,19}$", var.project))
    error_message = "Use 3 to 20 lowercase letters, digits or hyphens, starting with a letter."
  }
}

variable "region" {
  description = "AWS region. eu-central-1 is Frankfurt."
  type        = string
  default     = "eu-central-1"
}

variable "use_emulator" {
  description = "Send all requests to a local emulator instead of real AWS."
  type        = bool
  default     = true
}

variable "emulator_url" {
  type    = string
  default = "http://localhost:4566"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "container_image" {
  description = "Public image of the API that the server runs."
  type        = string
  default     = "ghcr.io/ntisarpongfelix33-maker/bonn-access-api:latest"
}
