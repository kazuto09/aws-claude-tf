# Primary Region Outputs
output "primary_vpc_id" {
  description = "Primary VPC ID"
  value       = module.primary_vpc.vpc_id
}

output "primary_alb_dns_name" {
  description = "Primary ALB DNS name"
  value       = module.primary_alb.alb_dns_name
}

output "primary_alb_arn" {
  description = "Primary ALB ARN"
  value       = module.primary_alb.alb_arn
}

output "primary_target_group_arn" {
  description = "Primary target group ARN"
  value       = module.primary_alb.target_group_arn
}

# Secondary Region Outputs
output "secondary_vpc_id" {
  description = "Secondary VPC ID"
  value       = module.secondary_vpc.vpc_id
}

output "secondary_alb_dns_name" {
  description = "Secondary ALB DNS name"
  value       = module.secondary_alb.alb_dns_name
}

output "secondary_alb_arn" {
  description = "Secondary ALB ARN"
  value       = module.secondary_alb.alb_arn
}

output "secondary_target_group_arn" {
  description = "Secondary target group ARN"
  value       = module.secondary_alb.target_group_arn
}

# Route53 Outputs
output "application_domain" {
  description = "Application domain name"
  value       = local.full_domain_name
}

output "primary_health_check_id" {
  description = "Primary health check ID"
  value       = module.route53.primary_health_check_id
}

output "secondary_health_check_id" {
  description = "Secondary health check ID"
  value       = module.route53.secondary_health_check_id
}

# Certificate Outputs
output "primary_certificate_arn" {
  description = "Primary ACM certificate ARN"
  value       = module.primary_acm.certificate_arn
}

output "secondary_certificate_arn" {
  description = "Secondary ACM certificate ARN"
  value       = module.secondary_acm.certificate_arn
}

# RDS Outputs
output "primary_rds_endpoint" {
  description = "Primary RDS endpoint"
  value       = module.primary_rds.db_instance_endpoint
}

output "primary_rds_address" {
  description = "Primary RDS address"
  value       = module.primary_rds.db_instance_address
}

output "secondary_rds_endpoint" {
  description = "Secondary RDS endpoint"
  value       = module.secondary_rds.db_instance_endpoint
}

output "secondary_rds_address" {
  description = "Secondary RDS address"
  value       = module.secondary_rds.db_instance_address
}

# EC2/ASG Outputs
output "primary_asg_name" {
  description = "Primary Auto Scaling Group name"
  value       = module.primary_ec2_asg.autoscaling_group_name
}

output "secondary_asg_name" {
  description = "Secondary Auto Scaling Group name"
  value       = module.secondary_ec2_asg.autoscaling_group_name
}
