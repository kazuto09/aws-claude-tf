# Multi-Region Redundant Infrastructure - Dev Environment

locals {
  primary_name_prefix   = "${var.project_name}-${var.environment}-apne1"
  secondary_name_prefix = "${var.project_name}-${var.environment}-usw2"
  full_domain_name      = "${var.subdomain}.${var.domain_name}"
}

# ============================================================================
# Primary Region Resources (ap-northeast-1)
# ============================================================================

module "primary_vpc" {
  source = "../../modules/vpc"

  providers = {
    aws = aws.primary
  }

  cidr_block         = var.primary_vpc_cidr
  availability_zones = var.primary_availability_zones
  name_prefix        = local.primary_name_prefix
  tags               = var.common_tags
}

module "primary_alb_security_group" {
  source = "../../modules/security-group"

  providers = {
    aws = aws.primary
  }

  vpc_id       = module.primary_vpc.vpc_id
  name_prefix  = local.primary_name_prefix
  enable_http  = true
  enable_https = true
  tags         = var.common_tags
}

# Security Group for EC2 instances
resource "aws_security_group" "primary_ec2" {
  provider = aws.primary

  name        = "${local.primary_name_prefix}-ec2-sg"
  description = "Security group for EC2 instances"
  vpc_id      = module.primary_vpc.vpc_id

  tags = merge(
    var.common_tags,
    {
      Name = "${local.primary_name_prefix}-ec2-sg"
    }
  )
}

resource "aws_vpc_security_group_ingress_rule" "primary_ec2_http_from_alb" {
  provider = aws.primary

  security_group_id            = aws_security_group.primary_ec2.id
  description                  = "Allow HTTP from ALB"
  referenced_security_group_id = module.primary_alb_security_group.security_group_id
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"

  tags = merge(
    var.common_tags,
    {
      Name = "${local.primary_name_prefix}-ec2-http-from-alb"
    }
  )
}

resource "aws_vpc_security_group_egress_rule" "primary_ec2_all" {
  provider = aws.primary

  security_group_id = aws_security_group.primary_ec2.id
  description       = "Allow all outbound traffic"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"

  tags = merge(
    var.common_tags,
    {
      Name = "${local.primary_name_prefix}-ec2-egress-all"
    }
  )
}

# Security Group for RDS
resource "aws_security_group" "primary_rds" {
  provider = aws.primary

  name        = "${local.primary_name_prefix}-rds-sg"
  description = "Security group for RDS"
  vpc_id      = module.primary_vpc.vpc_id

  tags = merge(
    var.common_tags,
    {
      Name = "${local.primary_name_prefix}-rds-sg"
    }
  )
}

resource "aws_vpc_security_group_ingress_rule" "primary_rds_mysql_from_ec2" {
  provider = aws.primary

  security_group_id            = aws_security_group.primary_rds.id
  description                  = "Allow MySQL from EC2"
  referenced_security_group_id = aws_security_group.primary_ec2.id
  from_port                    = 3306
  to_port                      = 3306
  ip_protocol                  = "tcp"

  tags = merge(
    var.common_tags,
    {
      Name = "${local.primary_name_prefix}-rds-mysql-from-ec2"
    }
  )
}

module "primary_acm" {
  source = "../../modules/acm"

  providers = {
    aws = aws.primary
  }

  domain_name       = local.full_domain_name
  route53_zone_id   = var.route53_zone_id
  name_prefix       = local.primary_name_prefix
  tags              = var.common_tags
}

module "primary_alb" {
  source = "../../modules/alb"

  providers = {
    aws = aws.primary
  }

  name_prefix                    = local.primary_name_prefix
  vpc_id                         = module.primary_vpc.vpc_id
  subnet_ids                     = module.primary_vpc.public_subnet_ids
  security_group_ids             = [module.primary_alb_security_group.security_group_id]
  certificate_arn                = module.primary_acm.certificate_arn
  enable_deletion_protection     = var.enable_deletion_protection
  enable_http_to_https_redirect  = true
  health_check_path              = var.health_check_path
  tags                           = var.common_tags
}

# RDS for WordPress
module "primary_rds" {
  source = "../../modules/rds"

  providers = {
    aws = aws.primary
  }

  name_prefix            = local.primary_name_prefix
  subnet_ids             = module.primary_vpc.private_subnet_ids
  vpc_security_group_ids = [aws_security_group.primary_rds.id]

  engine                  = "mysql"
  engine_version          = var.db_engine_version
  instance_class          = var.db_instance_class
  allocated_storage       = var.db_allocated_storage
  database_name           = var.db_name
  master_username         = var.db_username
  master_password         = var.db_password

  multi_az                = var.db_multi_az
  backup_retention_period = var.db_backup_retention_period
  deletion_protection     = var.db_deletion_protection
  skip_final_snapshot     = var.db_skip_final_snapshot

  tags = var.common_tags
}

# EC2 Auto Scaling Group for WordPress
module "primary_ec2_asg" {
  source = "../../modules/ec2-asg"

  providers = {
    aws = aws.primary
  }

  name_prefix        = local.primary_name_prefix
  subnet_ids         = module.primary_vpc.private_subnet_ids
  security_group_ids = [aws_security_group.primary_ec2.id]
  target_group_arns  = [module.primary_alb.target_group_arn]

  instance_type    = var.ec2_instance_type
  min_size         = var.ec2_min_size
  max_size         = var.ec2_max_size
  desired_capacity = var.ec2_desired_capacity

  db_host     = module.primary_rds.db_instance_address
  db_name     = var.db_name
  db_user     = var.db_username
  db_password = var.db_password

  enable_autoscaling_policy = var.enable_autoscaling_policy

  tags = var.common_tags
}

# ============================================================================
# Secondary Region Resources (us-west-2)
# ============================================================================

module "secondary_vpc" {
  source = "../../modules/vpc"

  providers = {
    aws = aws.secondary
  }

  cidr_block         = var.secondary_vpc_cidr
  availability_zones = var.secondary_availability_zones
  name_prefix        = local.secondary_name_prefix
  tags               = var.common_tags
}

module "secondary_alb_security_group" {
  source = "../../modules/security-group"

  providers = {
    aws = aws.secondary
  }

  vpc_id       = module.secondary_vpc.vpc_id
  name_prefix  = local.secondary_name_prefix
  enable_http  = true
  enable_https = true
  tags         = var.common_tags
}

# Security Group for EC2 instances
resource "aws_security_group" "secondary_ec2" {
  provider = aws.secondary

  name        = "${local.secondary_name_prefix}-ec2-sg"
  description = "Security group for EC2 instances"
  vpc_id      = module.secondary_vpc.vpc_id

  tags = merge(
    var.common_tags,
    {
      Name = "${local.secondary_name_prefix}-ec2-sg"
    }
  )
}

resource "aws_vpc_security_group_ingress_rule" "secondary_ec2_http_from_alb" {
  provider = aws.secondary

  security_group_id            = aws_security_group.secondary_ec2.id
  description                  = "Allow HTTP from ALB"
  referenced_security_group_id = module.secondary_alb_security_group.security_group_id
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"

  tags = merge(
    var.common_tags,
    {
      Name = "${local.secondary_name_prefix}-ec2-http-from-alb"
    }
  )
}

resource "aws_vpc_security_group_egress_rule" "secondary_ec2_all" {
  provider = aws.secondary

  security_group_id = aws_security_group.secondary_ec2.id
  description       = "Allow all outbound traffic"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"

  tags = merge(
    var.common_tags,
    {
      Name = "${local.secondary_name_prefix}-ec2-egress-all"
    }
  )
}

# Security Group for RDS
resource "aws_security_group" "secondary_rds" {
  provider = aws.secondary

  name        = "${local.secondary_name_prefix}-rds-sg"
  description = "Security group for RDS"
  vpc_id      = module.secondary_vpc.vpc_id

  tags = merge(
    var.common_tags,
    {
      Name = "${local.secondary_name_prefix}-rds-sg"
    }
  )
}

resource "aws_vpc_security_group_ingress_rule" "secondary_rds_mysql_from_ec2" {
  provider = aws.secondary

  security_group_id            = aws_security_group.secondary_rds.id
  description                  = "Allow MySQL from EC2"
  referenced_security_group_id = aws_security_group.secondary_ec2.id
  from_port                    = 3306
  to_port                      = 3306
  ip_protocol                  = "tcp"

  tags = merge(
    var.common_tags,
    {
      Name = "${local.secondary_name_prefix}-rds-mysql-from-ec2"
    }
  )
}

module "secondary_acm" {
  source = "../../modules/acm"

  providers = {
    aws = aws.secondary
  }

  domain_name       = local.full_domain_name
  route53_zone_id   = var.route53_zone_id
  name_prefix       = local.secondary_name_prefix
  tags              = var.common_tags
}

module "secondary_alb" {
  source = "../../modules/alb"

  providers = {
    aws = aws.secondary
  }

  name_prefix                    = local.secondary_name_prefix
  vpc_id                         = module.secondary_vpc.vpc_id
  subnet_ids                     = module.secondary_vpc.public_subnet_ids
  security_group_ids             = [module.secondary_alb_security_group.security_group_id]
  certificate_arn                = module.secondary_acm.certificate_arn
  enable_deletion_protection     = var.enable_deletion_protection
  enable_http_to_https_redirect  = true
  health_check_path              = var.health_check_path
  tags                           = var.common_tags
}

# RDS for WordPress
module "secondary_rds" {
  source = "../../modules/rds"

  providers = {
    aws = aws.secondary
  }

  name_prefix            = local.secondary_name_prefix
  subnet_ids             = module.secondary_vpc.private_subnet_ids
  vpc_security_group_ids = [aws_security_group.secondary_rds.id]

  engine                  = "mysql"
  engine_version          = var.db_engine_version
  instance_class          = var.db_instance_class
  allocated_storage       = var.db_allocated_storage
  database_name           = var.db_name
  master_username         = var.db_username
  master_password         = var.db_password

  multi_az                = var.db_multi_az
  backup_retention_period = var.db_backup_retention_period
  deletion_protection     = var.db_deletion_protection
  skip_final_snapshot     = var.db_skip_final_snapshot

  tags = var.common_tags
}

# EC2 Auto Scaling Group for WordPress
module "secondary_ec2_asg" {
  source = "../../modules/ec2-asg"

  providers = {
    aws = aws.secondary
  }

  name_prefix        = local.secondary_name_prefix
  subnet_ids         = module.secondary_vpc.private_subnet_ids
  security_group_ids = [aws_security_group.secondary_ec2.id]
  target_group_arns  = [module.secondary_alb.target_group_arn]

  instance_type    = var.ec2_instance_type
  min_size         = var.ec2_min_size
  max_size         = var.ec2_max_size
  desired_capacity = var.ec2_desired_capacity

  db_host     = module.secondary_rds.db_instance_address
  db_name     = var.db_name
  db_user     = var.db_username
  db_password = var.db_password

  enable_autoscaling_policy = var.enable_autoscaling_policy

  tags = var.common_tags
}

# ============================================================================
# Route53 Configuration (Global)
# ============================================================================

module "route53" {
  source = "../../modules/route53"

  providers = {
    aws = aws.global
  }

  zone_id                 = var.route53_zone_id
  record_name             = local.full_domain_name
  name_prefix             = "${var.project_name}-${var.environment}"
  routing_policy          = var.routing_policy
  primary_alb_dns_name    = module.primary_alb.alb_dns_name
  primary_alb_zone_id     = module.primary_alb.alb_zone_id
  secondary_alb_dns_name  = module.secondary_alb.alb_dns_name
  secondary_alb_zone_id   = module.secondary_alb.alb_zone_id
  primary_region          = var.primary_region
  secondary_region        = var.secondary_region
  primary_weight          = var.primary_weight
  secondary_weight        = var.secondary_weight
  enable_health_check     = true
  health_check_path       = var.health_check_path
  evaluate_target_health  = true
  tags                    = var.common_tags
}
