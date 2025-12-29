output "zone_id" {
  description = "Route53 Hosted Zone ID"
  value       = data.aws_route53_zone.main.zone_id
}

output "zone_name" {
  description = "Route53 Hosted Zone name"
  value       = data.aws_route53_zone.main.name
}

output "primary_record_fqdn" {
  description = "FQDN of primary record"
  value       = aws_route53_record.primary.fqdn
}

output "secondary_record_fqdn" {
  description = "FQDN of secondary record"
  value       = aws_route53_record.secondary.fqdn
}

output "primary_health_check_id" {
  description = "Primary region health check ID"
  value       = var.enable_health_check ? aws_route53_health_check.primary[0].id : null
}

output "secondary_health_check_id" {
  description = "Secondary region health check ID"
  value       = var.enable_health_check ? aws_route53_health_check.secondary[0].id : null
}
