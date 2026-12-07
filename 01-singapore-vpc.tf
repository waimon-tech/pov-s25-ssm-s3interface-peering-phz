data "aws_availability_zones" "singapore" {
  state    = "available"
  provider = aws.singapore
  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }
}

#############################################################
# singapore_hub VPC 
#############################################################
resource "aws_vpc" "singapore_hub_vpc" {
  provider             = aws.singapore
  cidr_block           = var.singapore_hub_vpc_address_space
  enable_dns_support   = true # default is true
  enable_dns_hostnames = true

  tags = {
    Name        = "${var.singapore_hub_prefix}-vpc"
    environment = "${var.singapore_hub_environment}"
  }
}

resource "aws_subnet" "singapore_hub_private_subnet01" {
  provider          = aws.singapore
  vpc_id            = aws_vpc.singapore_hub_vpc.id
  cidr_block        = var.singapore_hub_private_subnet_cidr[0]
  availability_zone = data.aws_availability_zones.singapore.names[0]

  tags = {
    Name = "${var.singapore_hub_prefix}-private-subnet01-${var.singapore_hub_region}"
  }
}


resource "aws_route_table" "singapore_hub_private_rtb01" {
  provider = aws.singapore
  vpc_id   = aws_vpc.singapore_hub_vpc.id

  tags = {
    Name = "${var.singapore_hub_prefix}-private-rtb01"
  }
}


resource "aws_route_table_association" "singapore_hub_private_subnet01_association" {
  subnet_id      = aws_subnet.singapore_hub_private_subnet01.id
  route_table_id = aws_route_table.singapore_hub_private_rtb01.id
}


#############################################################
# singapore_spoke VPC 
#############################################################
resource "aws_vpc" "singapore_spoke_vpc" {
  provider             = aws.singapore
  cidr_block           = var.singapore_spoke_vpc_address_space
  enable_dns_support   = true # default is true
  enable_dns_hostnames = true

  tags = {
    Name        = "${var.singapore_spoke_prefix}-vpc"
    environment = "${var.singapore_spoke_environment}"
  }
}

resource "aws_subnet" "singapore_spoke_private_subnet01" {
  provider          = aws.singapore
  vpc_id            = aws_vpc.singapore_spoke_vpc.id
  cidr_block        = var.singapore_spoke_private_subnet_cidr[0]
  availability_zone = data.aws_availability_zones.singapore.names[0]

  tags = {
    Name = "${var.singapore_spoke_prefix}-private-subnet01-${var.singapore_spoke_region}"
  }
}


resource "aws_route_table" "singapore_spoke_private_rtb01" {
  provider = aws.singapore
  vpc_id   = aws_vpc.singapore_spoke_vpc.id

  tags = {
    Name = "${var.singapore_spoke_prefix}-private-rtb01"
  }
}


resource "aws_route_table_association" "singapore_spoke_private_subnet01_association" {
  subnet_id      = aws_subnet.singapore_spoke_private_subnet01.id
  route_table_id = aws_route_table.singapore_spoke_private_rtb01.id
}