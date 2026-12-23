variable "name" {
  description = "Application name used as a prefix."
  type        = string
  default     = "my-app"
}

variable "environment" {
  description = "Environment name, for example prod."
  type        = string
  default     = "prod"
}

variable "primary_region" {
  description = "Primary AWS region."
  type        = string
  default     = "us-east-1"
}

variable "secondary_region" {
  description = "Secondary (DR) AWS region."
  type        = string
  default     = "us-west-2"
}

variable "domain_name" {
  description = "Public DNS name for the app, for example app.example.com"
  type        = string
  default     = "app.example.com"
}

variable "hosted_zone_id" {
  description = "Route 53 hosted zone ID for domain_name. Leave empty to skip DNS records."
  type        = string
  default     = ""
}

variable "image" {
  description = "Container image to run in both regions."
  type        = string
  default     = "public.ecr.aws/docker/library/nginx:stable"
}

variable "container_port" {
  description = "Port the container listens on."
  type        = number
  default     = 80
}

variable "health_check_path" {
  description = "Health check path on the container."
  type        = string
  default     = "/"
}

variable "primary_desired_count" {
  description = "Task count in the primary region."
  type        = number
  default     = 2
}

variable "secondary_desired_count" {
  description = "Task count in the secondary region (1 = pilot light, higher = warm standby)."
  type        = number
  default     = 1
}

variable "backup_retention_days" {
  description = "Days to retain AWS Backup recovery points."
  type        = number
  default     = 35
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}
