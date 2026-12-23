output "alb_dns_name" {
  description = "DNS name of this region's ALB."
  value       = aws_lb.this.dns_name
}

output "alb_zone_id" {
  description = "Hosted zone ID of this region's ALB."
  value       = aws_lb.this.zone_id
}

output "cluster_name" {
  description = "ECS cluster name in this region."
  value       = aws_ecs_cluster.this.name
}

output "service_name" {
  description = "ECS service name in this region."
  value       = aws_ecs_service.this.name
}

output "vpc_id" {
  description = "VPC ID in this region."
  value       = aws_vpc.this.id
}
