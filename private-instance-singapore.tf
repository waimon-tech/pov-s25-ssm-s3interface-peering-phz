
#############################################################
# singapore_spoke PRIVATE INSTANCE 01
#
# AMI              : Packer Ubuntu AMI (SSM Agent removed)
# Region           : ap-southeast-1
#
# SSM Agent installation:
# singapore_spoke EC2
#    -> VPC Peering with Singapore Hub
#    -> singapore_hub VPC S3 Interface Endpoint
#    -> Amazon S3
#############################################################


#############################################################
# 1. AMI for Singapore Spoke Private Instance
#############################################################

data "aws_ami" "singapore_spoke_private_instance_ami" {

  owners = ["272694330656"]

  filter {
    name   = "image-id"
    values = ["ami-0a9400f4caa7d25fa"]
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
# 2. singapore_spoke PRIVATE EC2
#############################################################

resource "aws_instance" "singapore_spoke_private_instance" {
  provider = aws.singapore
  ami           = data.aws_ami.singapore_spoke_private_instance_ami.id
  instance_type = var.aws_instance_type
  subnet_id = aws_subnet.singapore_spoke_private_subnet01.id
  iam_instance_profile = aws_iam_instance_profile.singapore_spoke_session_manager_profile.name
  vpc_security_group_ids = [
    aws_security_group.singapore_spoke_sg.id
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
    Name        = "${var.singapore_spoke_prefix}-private-instance01"
    environment = var.singapore_spoke_environment
    Service     = "singapore_spoke"
  }

}
