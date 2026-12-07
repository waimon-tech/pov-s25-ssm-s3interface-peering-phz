
#!/bin/bash

SSM_AGENT_URL="https://s3.ap-southeast-1.amazonaws.com/amazon-ssm-ap-southeast-1/latest/debian_amd64/amazon-ssm-agent.deb"

cd /tmp

# Download SSM Agent with retry
for attempt in {1..5}; do
    if curl -fL --connect-timeout 15 \
        -o amazon-ssm-agent.deb "$SSM_AGENT_URL"; then
        break
    fi

    echo "Download failed. Retrying..."
    sleep 15
done

# Verify download
test -s amazon-ssm-agent.deb || exit 1

# Install SSM Agent
dpkg -i amazon-ssm-agent.deb

# Enable and start SSM Agent
systemctl enable amazon-ssm-agent
systemctl restart amazon-ssm-agent
