output "primary_alb_dns_name" {
  description = "ALB DNS name in the primary region."
  value       = module.primary.alb_dns_name
}

output "secondary_alb_dns_name" {
  description = "ALB DNS name in the secondary region."
  value       = module.secondary.alb_dns_name
}

output "primary_bucket" {
  description = "Primary S3 bucket name."
  value       = aws_s3_bucket.primary.bucket
}

output "secondary_bucket" {
  description = "Secondary (replica) S3 bucket name."
  value       = aws_s3_bucket.secondary.bucket
}

output "domain_name" {
  description = "Public DNS name (failover records created when hosted_zone_id is set)."
  value       = var.domain_name
}
