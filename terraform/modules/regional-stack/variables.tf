variable "name" {
  description = "Name prefix for this regional stack."
  type        = string
}

variable "image" {
  description = "Container image to run."
  type        = string
}

variable "container_port" {
  description = "Port the container listens on."
  type        = number
  default     = 80
}

variable "health_check_path" {
  description = "Health check path."
  type        = string
  default     = "/"
}

variable "desired_count" {
  description = "Number of ECS tasks to run in this region."
  type        = number
  default     = 1
}

variable "cpu" {
  description = "Task CPU units."
  type        = number
  default     = 256
}

variable "memory" {
  description = "Task memory in MiB."
  type        = number
  default     = 512
}

variable "vpc_cidr" {
  description = "CIDR block for the regional VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "environment" {
  description = "Extra environment variables for the container."
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}
