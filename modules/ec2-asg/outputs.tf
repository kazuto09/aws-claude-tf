output "launch_template_id" {
  description = "Launch template ID"
  value       = aws_launch_template.main.id
}

output "launch_template_latest_version" {
  description = "Launch template latest version"
  value       = aws_launch_template.main.latest_version
}

output "autoscaling_group_id" {
  description = "Auto Scaling Group ID"
  value       = aws_autoscaling_group.main.id
}

output "autoscaling_group_name" {
  description = "Auto Scaling Group name"
  value       = aws_autoscaling_group.main.name
}

output "autoscaling_group_arn" {
  description = "Auto Scaling Group ARN"
  value       = aws_autoscaling_group.main.arn
}

output "scale_up_policy_arn" {
  description = "Scale up policy ARN"
  value       = var.enable_autoscaling_policy ? aws_autoscaling_policy.scale_up[0].arn : null
}

output "scale_down_policy_arn" {
  description = "Scale down policy ARN"
  value       = var.enable_autoscaling_policy ? aws_autoscaling_policy.scale_down[0].arn : null
}
