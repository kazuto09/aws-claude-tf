variable "zone_id" {
  description = "Route53 Hosted Zone ID"
  type        = string
}

variable "record_name" {
  description = "DNS record name (e.g., 'example.com' or 'www.example.com')"
  type        = string
}

variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
}

variable "routing_policy" {
  description = "Routing policy (weighted or failover)"
  type        = string
  default     = "weighted"
  validation {
    condition     = contains(["weighted", "failover"], var.routing_policy)
    error_message = "Routing policy must be either 'weighted' or 'failover'"
  }
}

variable "primary_alb_dns_name" {
  description = "Primary ALB DNS name"
  type        = string
}

variable "primary_alb_zone_id" {
  description = "Primary ALB Route53 Zone ID"
  type        = string
}

variable "secondary_alb_dns_name" {
  description = "Secondary ALB DNS name"
  type        = string
}

variable "secondary_alb_zone_id" {
  description = "Secondary ALB Route53 Zone ID"
  type        = string
}

variable "primary_region" {
  description = "Primary region name"
  type        = string
}

variable "secondary_region" {
  description = "Secondary region name"
  type        = string
}

variable "primary_weight" {
  description = "Weight for primary region (weighted routing)"
  type        = number
  default     = 50
}

variable "secondary_weight" {
  description = "Weight for secondary region (weighted routing)"
  type        = number
  default     = 50
}

variable "enable_health_check" {
  description = "Enable health checks for ALBs"
  type        = bool
  default     = true
}

variable "health_check_path" {
  description = "Health check path"
  type        = string
  default     = "/"
}

variable "health_check_interval" {
  description = "Health check interval (10 or 30 seconds)"
  type        = number
  default     = 30
  validation {
    condition     = contains([10, 30], var.health_check_interval)
    error_message = "Health check interval must be either 10 or 30 seconds"
  }
}

variable "health_check_failure_threshold" {
  description = "Number of consecutive failures before marking unhealthy"
  type        = number
  default     = 3
}

variable "evaluate_target_health" {
  description = "Evaluate target health for alias records"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}
