# Common Variables
variable "project_name" {
  description = "Project name"
  type        = string
  default     = "example"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

# Region Configuration
variable "primary_region" {
  description = "Primary region"
  type        = string
  default     = "ap-northeast-1"
}

variable "secondary_region" {
  description = "Secondary region"
  type        = string
  default     = "us-west-2"
}

# Network Configuration
variable "primary_vpc_cidr" {
  description = "CIDR block for primary VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "secondary_vpc_cidr" {
  description = "CIDR block for secondary VPC"
  type        = string
  default     = "10.1.0.0/16"
}

variable "primary_availability_zones" {
  description = "Availability zones for primary region"
  type        = list(string)
  default     = ["ap-northeast-1a", "ap-northeast-1c"]
}

variable "secondary_availability_zones" {
  description = "Availability zones for secondary region"
  type        = list(string)
  default     = ["us-west-2a", "us-west-2b"]
}

# DNS Configuration
# TODO: ユーザーが設定する必要がある項目
variable "route53_zone_id" {
  description = "Route53 Hosted Zone ID (既存のHosted Zoneを使用)"
  type        = string
  # default = "Z1234567890ABC"  # 実際のZone IDに置き換える
}

variable "domain_name" {
  description = "Domain name for ACM certificate"
  type        = string
  # default = "example.com"  # 実際のドメイン名に置き換える
}

variable "subdomain" {
  description = "Subdomain for the application"
  type        = string
  default     = "app"
}

# Route53 Routing Configuration
variable "routing_policy" {
  description = "Route53 routing policy (weighted or failover)"
  type        = string
  default     = "weighted"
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

# ALB Configuration
variable "enable_deletion_protection" {
  description = "Enable deletion protection for ALB"
  type        = bool
  default     = false
}

variable "health_check_path" {
  description = "Health check path"
  type        = string
  default     = "/"
}

# RDS Configuration
variable "db_engine_version" {
  description = "MySQL engine version"
  type        = string
  default     = "8.0"
}

variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "db_allocated_storage" {
  description = "Allocated storage for RDS (GB)"
  type        = number
  default     = 20
}

variable "db_name" {
  description = "Database name"
  type        = string
  default     = "wordpress"
}

variable "db_username" {
  description = "Database master username"
  type        = string
  default     = "admin"
}

variable "db_password" {
  description = "Database master password"
  type        = string
  sensitive   = true
  # TODO: ユーザーが設定する必要がある（terraform.tfvarsで指定）
}

variable "db_multi_az" {
  description = "Enable Multi-AZ deployment for RDS"
  type        = bool
  default     = false
}

variable "db_backup_retention_period" {
  description = "Backup retention period in days"
  type        = number
  default     = 7
}

variable "db_deletion_protection" {
  description = "Enable deletion protection for RDS"
  type        = bool
  default     = false
}

variable "db_skip_final_snapshot" {
  description = "Skip final snapshot on RDS deletion"
  type        = bool
  default     = true
}

# EC2/ASG Configuration
variable "ec2_instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "ec2_min_size" {
  description = "Minimum number of EC2 instances"
  type        = number
  default     = 1
}

variable "ec2_max_size" {
  description = "Maximum number of EC2 instances"
  type        = number
  default     = 3
}

variable "ec2_desired_capacity" {
  description = "Desired number of EC2 instances"
  type        = number
  default     = 2
}

variable "enable_autoscaling_policy" {
  description = "Enable auto scaling policy based on CPU utilization"
  type        = bool
  default     = true
}

# Common Tags
variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}
