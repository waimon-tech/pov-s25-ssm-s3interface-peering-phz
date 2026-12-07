
################################################################
# Route 53 Private Hosted Zone for Singapore Hub VPC Endpoints
################################################################

# S3 Private Hosted Zone
resource "aws_route53_zone" "singapore_hub_s3" {
  provider = aws.singapore
  name     = "s3.${var.singapore_hub_region}.amazonaws.com"

  vpc {
    vpc_id = aws_vpc.singapore_hub_vpc.id
  }

  vpc {
    vpc_id = aws_vpc.singapore_spoke_vpc.id
  }

  lifecycle {
    ignore_changes = [vpc]
  }

  tags = {
    Name        = "${var.singapore_hub_prefix}-s3-zone"
    environment = var.singapore_hub_environment
  }
}

# S3 DNS record 01
resource "aws_route53_record" "singapore_hub_s3_record_01" {
  provider = aws.singapore
  zone_id  = aws_route53_zone.singapore_hub_s3.zone_id
  name     = "s3.${var.singapore_hub_region}.amazonaws.com"
  type     = "A"

  alias {
    name                   = aws_vpc_endpoint.singapore_hub_s3.dns_entry[0].dns_name
    zone_id                = aws_vpc_endpoint.singapore_hub_s3.dns_entry[0].hosted_zone_id
    evaluate_target_health = false
  }
}

# S3 DNS record 02
resource "aws_route53_record" "singapore_hub_s3_record_02" {
  provider = aws.singapore
  zone_id  = aws_route53_zone.singapore_hub_s3.zone_id
  name     = "*.s3.${var.singapore_hub_region}.amazonaws.com"
  type     = "A"

  alias {
    name                   = aws_vpc_endpoint.singapore_hub_s3.dns_entry[0].dns_name
    zone_id                = aws_vpc_endpoint.singapore_hub_s3.dns_entry[0].hosted_zone_id
    evaluate_target_health = false
  }
}


# SSM Private Hosted Zone
resource "aws_route53_zone" "singapore_hub_ssm" {
  provider = aws.singapore
  name     = "ssm.${var.singapore_hub_region}.amazonaws.com"

  vpc {
    vpc_id = aws_vpc.singapore_hub_vpc.id
  }

  vpc {
    vpc_id = aws_vpc.singapore_spoke_vpc.id
  }

  tags = {
    Name        = "${var.singapore_hub_prefix}-ssm-zone"
    environment = var.singapore_hub_environment
  }
}

# SSM DNS record
resource "aws_route53_record" "singapore_hub_ssm_record" {
  provider = aws.singapore
  zone_id  = aws_route53_zone.singapore_hub_ssm.zone_id
  name     = "ssm.${var.singapore_hub_region}.amazonaws.com"
  type     = "A"

  alias {
    name                   = aws_vpc_endpoint.singapore_hub_ssm.dns_entry[0].dns_name
    zone_id                = aws_vpc_endpoint.singapore_hub_ssm.dns_entry[0].hosted_zone_id
    evaluate_target_health = false
  }
}


# SSM Messages Private Hosted Zone
resource "aws_route53_zone" "singapore_hub_ssm_messages" {
  provider = aws.singapore
  name     = "ssmmessages.${var.singapore_hub_region}.amazonaws.com"

  vpc {
    vpc_id = aws_vpc.singapore_hub_vpc.id
  }

  vpc {
    vpc_id = aws_vpc.singapore_spoke_vpc.id
  }

  tags = {
    Name        = "${var.singapore_hub_prefix}-ssm-messages-zone"
    environment = var.singapore_hub_environment
  }
}

# SSM Messages DNS record
resource "aws_route53_record" "singapore_hub_ssmmessages_record" {
  provider = aws.singapore
  zone_id  = aws_route53_zone.singapore_hub_ssm_messages.zone_id
  name     = "ssmmessages.${var.singapore_hub_region}.amazonaws.com"
  type     = "A"

  alias {
    name                   = aws_vpc_endpoint.singapore_hub_ssm_messages.dns_entry[0].dns_name
    zone_id                = aws_vpc_endpoint.singapore_hub_ssm_messages.dns_entry[0].hosted_zone_id
    evaluate_target_health = false
  }
}


# EC2 Messages Private Hosted Zone
resource "aws_route53_zone" "singapore_hub_ec2_messages" {
  provider = aws.singapore
  name     = "ec2messages.${var.singapore_hub_region}.amazonaws.com"

  vpc {
    vpc_id = aws_vpc.singapore_hub_vpc.id
  }

  vpc {
    vpc_id = aws_vpc.singapore_spoke_vpc.id
  }

  tags = {
    Name        = "${var.singapore_hub_prefix}-ec2-messages-zone"
    environment = var.singapore_hub_environment
  }
}

# EC2 Messages DNS record
resource "aws_route53_record" "singapore_hub_ec2messages_record" {
  provider = aws.singapore
  zone_id  = aws_route53_zone.singapore_hub_ec2_messages.zone_id
  name     = "ec2messages.${var.singapore_hub_region}.amazonaws.com"
  type     = "A"

  alias {
    name                   = aws_vpc_endpoint.singapore_hub_ec2_messages.dns_entry[0].dns_name
    zone_id                = aws_vpc_endpoint.singapore_hub_ec2_messages.dns_entry[0].hosted_zone_id
    evaluate_target_health = false
  }
}


################################################################
# Route 53 Private Hosted Zone for Tokyo Hub VPC Endpoints
################################################################

# Tokyo SSM Private Hosted Zone
resource "aws_route53_zone" "tokyo_hub_ssm" {
  provider = aws.tokyo
  name     = "ssm.${var.tokyo_hub_region}.amazonaws.com"

  vpc {
    vpc_id = aws_vpc.tokyo_hub_vpc.id
  }

  vpc {
    vpc_id = aws_vpc.tokyo_spoke_vpc.id
  }

  tags = {
    Name        = "${var.tokyo_hub_prefix}-ssm-zone"
    environment = var.tokyo_hub_environment
  }
}

# Tokyo SSM DNS record
resource "aws_route53_record" "tokyo_hub_ssm_record" {
  provider = aws.tokyo
  zone_id  = aws_route53_zone.tokyo_hub_ssm.zone_id
  name     = "ssm.${var.tokyo_hub_region}.amazonaws.com"
  type     = "A"

  alias {
    name                   = aws_vpc_endpoint.tokyo_hub_ssm.dns_entry[0].dns_name
    zone_id                = aws_vpc_endpoint.tokyo_hub_ssm.dns_entry[0].hosted_zone_id
    evaluate_target_health = false
  }
}


# Tokyo SSM Messages Private Hosted Zone
resource "aws_route53_zone" "tokyo_hub_ssm_messages" {
  provider = aws.tokyo
  name     = "ssmmessages.${var.tokyo_hub_region}.amazonaws.com"

  vpc {
    vpc_id = aws_vpc.tokyo_hub_vpc.id
  }

  vpc {
    vpc_id = aws_vpc.tokyo_spoke_vpc.id
  }

  tags = {
    Name        = "${var.tokyo_hub_prefix}-ssm-messages-zone"
    environment = var.tokyo_hub_environment
  }
}

# Tokyo  SSM Messages DNS record
resource "aws_route53_record" "tokyo_hub_ssmmessages_record" {
  provider = aws.tokyo
  zone_id  = aws_route53_zone.tokyo_hub_ssm_messages.zone_id
  name     = "ssmmessages.${var.tokyo_hub_region}.amazonaws.com"
  type     = "A"

  alias {
    name                   = aws_vpc_endpoint.tokyo_hub_ssm_messages.dns_entry[0].dns_name
    zone_id                = aws_vpc_endpoint.tokyo_hub_ssm_messages.dns_entry[0].hosted_zone_id
    evaluate_target_health = false
  }
}


# Tokyo  EC2 Messages Private Hosted Zone
resource "aws_route53_zone" "tokyo_hub_ec2_messages" {
  provider = aws.tokyo
  name     = "ec2messages.${var.tokyo_hub_region}.amazonaws.com"

  vpc {
    vpc_id = aws_vpc.tokyo_hub_vpc.id
  }

  vpc {
    vpc_id = aws_vpc.tokyo_spoke_vpc.id
  }

  tags = {
    Name        = "${var.tokyo_hub_prefix}-ec2-messages-zone"
    environment = var.tokyo_hub_environment
  }
}

# Tokyo  EC2 Messages DNS record
resource "aws_route53_record" "tokyo_hub_ec2messages_record" {
  provider = aws.tokyo
  zone_id  = aws_route53_zone.tokyo_hub_ec2_messages.zone_id
  name     = "ec2messages.${var.tokyo_hub_region}.amazonaws.com"
  type     = "A"

  alias {
    name                   = aws_vpc_endpoint.tokyo_hub_ec2_messages.dns_entry[0].dns_name
    zone_id                = aws_vpc_endpoint.tokyo_hub_ec2_messages.dns_entry[0].hosted_zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_zone_association" "tokyo_spoke" {
  provider = aws.singapore

  zone_id = aws_route53_zone.singapore_hub_s3.zone_id

  vpc_id     = aws_vpc.tokyo_spoke_vpc.id
  vpc_region = var.tokyo_spoke_region
}