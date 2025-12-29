# Route53 Module for Multi-Region Setup

# Data source for existing hosted zone
data "aws_route53_zone" "main" {
  zone_id      = var.zone_id
  private_zone = false
}

# Health Check for Primary Region
resource "aws_route53_health_check" "primary" {
  count = var.enable_health_check ? 1 : 0

  type              = "HTTPS"
  resource_path     = var.health_check_path
  fqdn              = var.primary_alb_dns_name
  port              = 443
  request_interval  = var.health_check_interval
  failure_threshold = var.health_check_failure_threshold

  tags = merge(
    var.tags,
    {
      Name   = "${var.name_prefix}-primary-health-check"
      Region = var.primary_region
    }
  )
}

# Health Check for Secondary Region
resource "aws_route53_health_check" "secondary" {
  count = var.enable_health_check ? 1 : 0

  type              = "HTTPS"
  resource_path     = var.health_check_path
  fqdn              = var.secondary_alb_dns_name
  port              = 443
  request_interval  = var.health_check_interval
  failure_threshold = var.health_check_failure_threshold

  tags = merge(
    var.tags,
    {
      Name   = "${var.name_prefix}-secondary-health-check"
      Region = var.secondary_region
    }
  )
}

# A Record for Primary Region (Weighted or Failover)
resource "aws_route53_record" "primary" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = var.record_name
  type    = "A"

  alias {
    name                   = var.primary_alb_dns_name
    zone_id                = var.primary_alb_zone_id
    evaluate_target_health = var.evaluate_target_health
  }

  set_identifier = "${var.name_prefix}-primary"

  dynamic "weighted_routing_policy" {
    for_each = var.routing_policy == "weighted" ? [1] : []
    content {
      weight = var.primary_weight
    }
  }

  dynamic "failover_routing_policy" {
    for_each = var.routing_policy == "failover" ? [1] : []
    content {
      type = "PRIMARY"
    }
  }

  health_check_id = var.enable_health_check ? aws_route53_health_check.primary[0].id : null
}

# A Record for Secondary Region (Weighted or Failover)
resource "aws_route53_record" "secondary" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = var.record_name
  type    = "A"

  alias {
    name                   = var.secondary_alb_dns_name
    zone_id                = var.secondary_alb_zone_id
    evaluate_target_health = var.evaluate_target_health
  }

  set_identifier = "${var.name_prefix}-secondary"

  dynamic "weighted_routing_policy" {
    for_each = var.routing_policy == "weighted" ? [1] : []
    content {
      weight = var.secondary_weight
    }
  }

  dynamic "failover_routing_policy" {
    for_each = var.routing_policy == "failover" ? [1] : []
    content {
      type = "SECONDARY"
    }
  }

  health_check_id = var.enable_health_check ? aws_route53_health_check.secondary[0].id : null
}
