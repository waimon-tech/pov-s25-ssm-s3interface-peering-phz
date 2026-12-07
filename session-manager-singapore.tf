#############################################################
# singapore_spoke IAM Role for Session Manager
#############################################################

# singapore_spoke IAM Role for EC2 instances to access Session Manager
resource "aws_iam_role" "singapore_spoke_session_manager_role" {
  provider = aws.singapore
  name     = "${var.singapore_spoke_prefix}-session-manager-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name        = "${var.singapore_spoke_prefix}-session-manager-role"
    environment = var.singapore_spoke_environment
  }
}

# Attach AWS managed policy for Session Manager
resource "aws_iam_role_policy_attachment" "singapore_spoke_session_manager_policy" {
  provider   = aws.singapore
  role       = aws_iam_role.singapore_spoke_session_manager_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# singapore_spoke Instance profile for EC2 instances
resource "aws_iam_instance_profile" "singapore_spoke_session_manager_profile" {
  provider = aws.singapore
  name     = "${var.singapore_spoke_prefix}-session-manager-profile"
  role     = aws_iam_role.singapore_spoke_session_manager_role.name

  tags = {
    Name        = "${var.singapore_spoke_prefix}-session-manager-profile"
    environment = var.singapore_spoke_environment
  }
}

#############################################################
# Singapore Hub VPC Endpoints for Session Manager 
#############################################################

# Singapore Hub VPC Endpoint for SSM
resource "aws_vpc_endpoint" "singapore_hub_ssm" {
  provider          = aws.singapore
  vpc_id            = aws_vpc.singapore_hub_vpc.id
  service_name      = "com.amazonaws.${var.singapore_hub_region}.ssm"
  vpc_endpoint_type = "Interface"
  subnet_ids = [
    aws_subnet.singapore_hub_private_subnet01.id
  ]
  security_group_ids  = [aws_security_group.singapore_hub_sg.id]
  private_dns_enabled = false

  tags = {
    Name        = "${var.singapore_hub_prefix}-ssm-endpoint"
    environment = var.singapore_hub_environment
  }
}

# Singapore Hub VPC Endpoint for SSM Messages
resource "aws_vpc_endpoint" "singapore_hub_ssm_messages" {
  provider          = aws.singapore
  vpc_id            = aws_vpc.singapore_hub_vpc.id
  service_name      = "com.amazonaws.${var.singapore_hub_region}.ssmmessages"
  vpc_endpoint_type = "Interface"
  subnet_ids = [
    aws_subnet.singapore_hub_private_subnet01.id
  ]
  security_group_ids  = [aws_security_group.singapore_hub_sg.id]
  private_dns_enabled = false

  tags = {
    Name        = "${var.singapore_hub_prefix}-ssm-messages-endpoint"
    environment = var.singapore_hub_environment
  }
}

# Singapore Hub VPC Endpoint for EC2 Messages
resource "aws_vpc_endpoint" "singapore_hub_ec2_messages" {
  provider          = aws.singapore
  vpc_id            = aws_vpc.singapore_hub_vpc.id
  service_name      = "com.amazonaws.${var.singapore_hub_region}.ec2messages"
  vpc_endpoint_type = "Interface"
  subnet_ids = [
    aws_subnet.singapore_hub_private_subnet01.id
  ]
  security_group_ids  = [aws_security_group.singapore_hub_sg.id]
  private_dns_enabled = false

  tags = {
    Name        = "${var.singapore_hub_prefix}-ec2-messages-endpoint"
    environment = var.singapore_hub_environment
  }
}