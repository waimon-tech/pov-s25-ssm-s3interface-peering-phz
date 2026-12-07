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