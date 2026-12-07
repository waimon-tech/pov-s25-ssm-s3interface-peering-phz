
#############################################################
# singapore_hub SECURITY GROUP
#############################################################

resource "aws_security_group" "singapore_hub_sg" {
  provider = aws.singapore
  name        = "${var.singapore_hub_prefix}-vpc-sg"
  description = "singapore_hub service security group"
  vpc_id      = aws_vpc.singapore_hub_vpc.id

  tags = {
    Name = "${var.singapore_hub_prefix}-sg"
  }
}

# Ingress rule for HTTPS traffic to S3 (for SSM Agent download via S3 Interface Endpoint) From singapore_spoke
resource "aws_vpc_security_group_ingress_rule" "singapore_hub_vpc_s3_https_egress" {
  provider = aws.singapore
  security_group_id = aws_security_group.singapore_hub_sg.id
  cidr_ipv4         = var.singapore_hub_vpc_address_space
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  description       = "HTTPS inbound for S3 access via Interface Endpoint"

  tags = {
    Name        = "${var.singapore_hub_prefix}-session-manager-s3-https-egress"
    environment = var.singapore_hub_environment
  }
}

# Allow HTTPS from Singapore Spoke to Singapore Hub S3 Endpoint
resource "aws_vpc_security_group_ingress_rule" "singapore_hub_s3_https_from_singapore_spoke" {
  provider = aws.singapore
  security_group_id = aws_security_group.singapore_hub_sg.id
  cidr_ipv4         = var.singapore_spoke_vpc_address_space
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  description       = "Allow HTTPS from Singapore Spoke to S3 Interface Endpoint"

  tags = {
    Name        = "${var.singapore_hub_prefix}-session-manager-s3-https-egress"
    environment = var.singapore_hub_environment
  }
}


# Allow HTTPS from Tokyo Spoke to Singapore Hub S3 Endpoint
resource "aws_vpc_security_group_ingress_rule" "singapore_hub_s3_https_from_tokyo_spoke" {
  provider = aws.singapore
  security_group_id = aws_security_group.singapore_hub_sg.id
  cidr_ipv4 = var.tokyo_spoke_vpc_address_space
  from_port   = 443
  to_port     = 443
  ip_protocol = "tcp"
  description = "Allow HTTPS from Tokyo Spoke to S3 Interface Endpoint"

  tags = {
    Name        = "s3-https-from-tokyo-spoke"
    environment = var.singapore_hub_environment
  }
}


# Egress rule for all outbound traffic (VPC endpoints need this for AWS service communication) singapore_hub
resource "aws_vpc_security_group_egress_rule" "singapore_hub_vpc_endpoint_all_egress" {
  provider = aws.singapore
  security_group_id = aws_security_group.singapore_hub_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
  description       = "All outbound traffic for VPC endpoint functionality"

  tags = {
    Name        = "${var.singapore_hub_prefix}-vpc-endpoint-all-egress"
    environment = var.singapore_hub_environment
  }
}


#############################################################
# singapore_spoke SECURITY GROUP
#############################################################

resource "aws_security_group" "singapore_spoke_sg" {
  provider = aws.singapore
  name        = "${var.singapore_spoke_prefix}-sessionmanager-sg"
  description = "singapore_spoke service security group"
  vpc_id      = aws_vpc.singapore_spoke_vpc.id

  tags = {
    Name = "${var.singapore_spoke_prefix}-sg"
  }
}



# Egress rule for HTTPS traffic to S3 (for SSM Agent download via S3 Interface Endpoint)
resource "aws_vpc_security_group_egress_rule" "singapore_spoke_session_manager_s3_https_egress" {
  provider = aws.singapore
  security_group_id = aws_security_group.singapore_spoke_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  description       = "HTTPS outbound for S3 access via Interface Endpoint"

  tags = {
    Name        = "${var.singapore_spoke_prefix}-session-manager-s3-https-egress"
    environment = var.singapore_spoke_environment
  }
}


#############################################################
# tokyo_hub SECURITY GROUP
#############################################################

resource "aws_security_group" "tokyo_hub_sg" {
  provider = aws.tokyo
  name        = "${var.tokyo_hub_prefix}-vpc-sg"
  description = "tokyo_hub service security group"
  vpc_id      = aws_vpc.tokyo_hub_vpc.id

  tags = {
    Name = "${var.tokyo_hub_prefix}-sg"
  }
}

# Ingress rule for HTTPS traffic to S3 (for SSM Agent download via S3 Interface Endpoint) From tokyo_spoke
resource "aws_vpc_security_group_ingress_rule" "tokyo_hub_vpc_s3_https_egress" {
  provider = aws.tokyo
  security_group_id = aws_security_group.tokyo_hub_sg.id
  cidr_ipv4         = var.tokyo_hub_vpc_address_space
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  description       = "HTTPS inbound for S3 access via Interface Endpoint"

  tags = {
    Name        = "${var.tokyo_hub_prefix}-session-manager-s3-https-egress"
    environment = var.tokyo_hub_environment
  }
}

# Allow HTTPS from Tokyo Spoke to Tokyo Hub SSM Endpoints
resource "aws_vpc_security_group_ingress_rule" "tokyo_hub_allow_spoke_https" {

  provider = aws.tokyo
  security_group_id = aws_security_group.tokyo_hub_sg.id
  cidr_ipv4 = var.tokyo_spoke_vpc_address_space
  from_port   = 443
  to_port     = 443
  ip_protocol = "tcp"

  description = "Allow HTTPS from Tokyo Spoke to Tokyo Hub SSM endpoints"

  tags = {
    Name = "tokyo-hub-allow-spoke-https"
  }
}

# Egress rule for all outbound traffic (VPC endpoints need this for AWS service communication) tokyo_hub
resource "aws_vpc_security_group_egress_rule" "tokyo_hub_vpc_endpoint_all_egress" {
  provider = aws.tokyo
  security_group_id = aws_security_group.tokyo_hub_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
  description       = "All outbound traffic for VPC endpoint functionality"

  tags = {
    Name        = "${var.tokyo_hub_prefix}-vpc-endpoint-all-egress"
    environment = var.tokyo_hub_environment
  }
}


#############################################################
# tokyo_spoke SECURITY GROUP
#############################################################

resource "aws_security_group" "tokyo_spoke_sg" {
  provider = aws.tokyo
  name        = "${var.tokyo_spoke_prefix}-sessionmanager-sg"
  description = "tokyo_spoke service security group"
  vpc_id      = aws_vpc.tokyo_spoke_vpc.id

  tags = {
    Name = "${var.tokyo_spoke_prefix}-sg"
  }
}



# Egress rule for HTTPS traffic to S3 (for SSM Agent download via S3 Interface Endpoint)
resource "aws_vpc_security_group_egress_rule" "tokyo_spoke_session_manager_s3_https_egress" {
  provider = aws.tokyo
  security_group_id = aws_security_group.tokyo_spoke_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  description       = "HTTPS outbound for S3 access via Interface Endpoint"

  tags = {
    Name        = "${var.tokyo_spoke_prefix}-session-manager-s3-https-egress"
    environment = var.tokyo_spoke_environment
  }
}