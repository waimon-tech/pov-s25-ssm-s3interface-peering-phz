
# ==================================
# singapore AMI
# ==================================

source "amazon-ebs" "singapore" {
  ami_name      = "${var.owner}-singapore-fakeservice-{{timestamp}}"
  region        = var.aws_singapore_region
  instance_type = var.aws_instance_type

  tags = {
    Name    = "${var.owner}-singapore-fakeservice"
    Service = "singapore"
  }

  source_ami_filter {
    filters = {
      virtualization-type = "hvm"
      name                = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
      root-device-type    = "ebs"
    }
    owners      = ["099720109477"]
    most_recent = true
  }

  communicator = "ssh"
  ssh_username = "ubuntu"
}

build {
  sources = ["source.amazon-ebs.singapore"]

  provisioner "shell" {
    inline = [
      "sudo apt-get update",
      "sudo apt-get install -y docker.io",
      "sudo systemctl enable --now docker",
      "sudo docker pull nicholasjackson/fake-service:v0.23.1",
      "sudo docker run -d --name singapore-service --restart unless-stopped -p 9001:9001 -e NAME=singapore -e LISTEN_ADDR=0.0.0.0:9001 nicholasjackson/fake-service:v0.23.1",
      "sudo snap remove amazon-ssm-agent || true",
      "sudo apt-get purge -y amazon-ssm-agent || true"
    ]
  }
}


# ==================================
# tokyo AMI
# ==================================

source "amazon-ebs" "tokyo" {
  ami_name      = "${var.owner}-tokyo-fakeservice-{{timestamp}}"
  region        = var.aws_tokyo_region
  instance_type = var.aws_instance_type

  tags = {
    Name    = "${var.owner}-tokyo-fakeservice"
    Service = "tokyo"
  }

  source_ami_filter {
    filters = {
      virtualization-type = "hvm"
      name                = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
      root-device-type    = "ebs"
    }
    owners      = ["099720109477"]
    most_recent = true
  }

  communicator = "ssh"
  ssh_username = "ubuntu"
}

build {
  sources = ["source.amazon-ebs.tokyo"]

  provisioner "shell" {
    inline = [
      "sudo apt-get update",
      "sudo apt-get install -y docker.io",
      "sudo systemctl enable --now docker",
      "sudo docker pull nicholasjackson/fake-service:v0.23.1",
      "sudo docker run -d --name tokyo-service --restart unless-stopped -p 9002:9002 -e NAME=tokyo -e LISTEN_ADDR=0.0.0.0:9002 nicholasjackson/fake-service:v0.23.1",
      "sudo snap remove amazon-ssm-agent || true",
      "sudo apt-get purge -y amazon-ssm-agent || true"
    ]
  }
}


# ==================================
# ireland AMI
# ==================================

source "amazon-ebs" "ireland" {
  ami_name      = "${var.owner}-ireland-fakeservice-{{timestamp}}"
  region        = var.aws_ireland_region
  instance_type = var.aws_instance_type

  tags = {
    Name    = "${var.owner}-ireland-fakeservice"
    Service = "ireland"
  }

  source_ami_filter {
    filters = {
      virtualization-type = "hvm"
      name                = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
      root-device-type    = "ebs"
    }
    owners      = ["099720109477"]
    most_recent = true
  }

  communicator = "ssh"
  ssh_username = "ubuntu"
}

build {
  sources = ["source.amazon-ebs.ireland"]

  provisioner "shell" {
    inline = [
      "sudo apt-get update",
      "sudo apt-get install -y docker.io",
      "sudo systemctl enable --now docker",
      "sudo docker pull nicholasjackson/fake-service:v0.23.1",
      "sudo docker run -d --name ireland-service --restart unless-stopped -p 9003:9003 -e NAME=ireland -e LISTEN_ADDR=0.0.0.0:9003 nicholasjackson/fake-service:v0.23.1",
      "sudo snap remove amazon-ssm-agent || true",
      "sudo apt-get purge -y amazon-ssm-agent || true"
    ]
  }
}