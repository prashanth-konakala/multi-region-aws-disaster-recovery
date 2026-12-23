# Route 53 failover: PRIMARY record is health-checked; when the check
# fails, DNS answers with the SECONDARY record instead.
# Records are only created when a hosted zone ID is supplied.

locals {
  dns_enabled = var.hosted_zone_id != ""
}

resource "aws_route53_health_check" "primary" {
  count             = local.dns_enabled ? 1 : 0
  fqdn              = module.primary.alb_dns_name
  port              = 80
  type              = "HTTP"
  resource_path     = var.health_check_path
  failure_threshold = 3
  request_interval  = 30

  tags = merge(var.tags, { Name = "${var.name}-${var.environment}-primary" })
}

resource "aws_route53_record" "primary" {
  count   = local.dns_enabled ? 1 : 0
  zone_id = var.hosted_zone_id
  name    = var.domain_name
  type    = "A"

  failover_routing_policy {
    type = "PRIMARY"
  }

  set_identifier  = "primary"
  health_check_id = aws_route53_health_check.primary[0].id

  alias {
    name                   = module.primary.alb_dns_name
    zone_id                = module.primary.alb_zone_id
    evaluate_target_health = true
  }
}

resource "aws_route53_record" "secondary" {
  count   = local.dns_enabled ? 1 : 0
  zone_id = var.hosted_zone_id
  name    = var.domain_name
  type    = "A"

  failover_routing_policy {
    type = "SECONDARY"
  }

  set_identifier = "secondary"

  alias {
    name                   = module.secondary.alb_dns_name
    zone_id                = module.secondary.alb_zone_id
    evaluate_target_health = true
  }
}
