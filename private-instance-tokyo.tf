
#############################################################
# TOKYO SPOKE PRIVATE INSTANCE 01
#
# EC2 Region       : ap-northeast-1
# S3 Endpoint      : ap-southeast-1 (Singapore Hub)
# SSM Agent Bucket : amazon-ssm-ap-southeast-1
#
# Architecture:
#
# Tokyo Spoke EC2
#       |
#       v
# Tokyo Spoke VPC
#       |
#       v
# Cross-Region VPC Peering
#       |
#       v
# Singapore Hub VPC
#       |
#       v
# S3 Interface Endpoint
#       |
#       v
# Amazon S3
#############################################################


#############################################################
# 1. AMI
#############################################################

data "aws_ami" "tokyo_spoke_private_instance_ami" {

  provider = aws.tokyo

  owners = ["272694330656"]

  filter {
    name   = "image-id"
    values = ["ami-033ff2911b08b2f49"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}


#############################################################
# 2. TOKYO SPOKE PRIVATE EC2 INSTANCE
#############################################################

resource "aws_instance" "tokyo_spoke_private_instance" {
  provider = aws.tokyo
  ami           = data.aws_ami.tokyo_spoke_private_instance_ami.id
  instance_type = var.aws_instance_type
  subnet_id = aws_subnet.tokyo_spoke_private_subnet01.id
  iam_instance_profile = aws_iam_instance_profile.tokyo_spoke_session_manager_profile.name
  vpc_security_group_ids = [
    aws_security_group.tokyo_spoke_sg.id
  ]

  # user_data = file("${path.module}/scripts/user-data-install-ssm-agent.sh")

  user_data_replace_on_change = true
  ###########################################################
  # 3. USER DATA - INSTALL SSM AGENT FROM SINGAPORE S3
  ###########################################################
  user_data = <<-EOF
#!/bin/bash

SSM_AGENT_URL="https://s3.ap-southeast-1.amazonaws.com/amazon-ssm-ap-southeast-1/latest/debian_amd64/amazon-ssm-agent.deb"

# Download SSM Agent from Singapore S3
cd /tmp

curl -fL -o amazon-ssm-agent.deb "$SSM_AGENT_URL"

# Install SSM Agent
dpkg -i amazon-ssm-agent.deb

# Enable and start SSM Agent
systemctl enable amazon-ssm-agent
systemctl start amazon-ssm-agent

EOF

  tags = {

    Name        = "${var.tokyo_spoke_prefix}-private-instance01"
    environment = var.tokyo_spoke_environment
    Service     = "tokyo_spoke"

  }

}
