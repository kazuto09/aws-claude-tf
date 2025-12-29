variable "vpc_id" {
  description = "VPC ID where security group will be created"
  type        = string
}

variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
}

variable "enable_http" {
  description = "Enable HTTP ingress rule"
  type        = bool
  default     = true
}

variable "enable_https" {
  description = "Enable HTTPS ingress rule"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}
