#############################################################
# tokyo_spoke AVAILABILITY ZONES
#############################################################

data "aws_availability_zones" "tokyo" {
  provider = aws.tokyo
  state    = "available"
}

#############################################################
# tokyo_hub VPC 
#############################################################
resource "aws_vpc" "tokyo_hub_vpc" {
  provider             = aws.tokyo
  cidr_block           = var.tokyo_hub_vpc_address_space
  enable_dns_support   = true # default is true
  enable_dns_hostnames = true

  tags = {
    Name        = "${var.tokyo_hub_prefix}-vpc"
    environment = "${var.tokyo_hub_environment}"
  }
}

resource "aws_subnet" "tokyo_hub_private_subnet01" {
  provider          = aws.tokyo
  vpc_id            = aws_vpc.tokyo_hub_vpc.id
  cidr_block        = var.tokyo_hub_private_subnet_cidr[0]
  availability_zone = data.aws_availability_zones.tokyo.names[0]

  tags = {
    Name = "${var.tokyo_hub_prefix}-private-subnet01-${var.tokyo_hub_region}"
  }
}


resource "aws_route_table" "tokyo_hub_private_rtb01" {
  provider = aws.tokyo
  vpc_id   = aws_vpc.tokyo_hub_vpc.id

  tags = {
    Name = "${var.tokyo_hub_prefix}-private-rtb01"
  }
}


resource "aws_route_table_association" "tokyo_hub_private_subnet01_association" {
  provider       = aws.tokyo
  subnet_id      = aws_subnet.tokyo_hub_private_subnet01.id
  route_table_id = aws_route_table.tokyo_hub_private_rtb01.id
}


#############################################################
# tokyo_spoke VPC 
#############################################################
resource "aws_vpc" "tokyo_spoke_vpc" {
  provider             = aws.tokyo
  cidr_block           = var.tokyo_spoke_vpc_address_space
  enable_dns_support   = true # default is true
  enable_dns_hostnames = true

  tags = {
    Name        = "${var.tokyo_spoke_prefix}-vpc"
    environment = "${var.tokyo_spoke_environment}"
  }
}

resource "aws_subnet" "tokyo_spoke_private_subnet01" {
  provider          = aws.tokyo
  vpc_id            = aws_vpc.tokyo_spoke_vpc.id
  cidr_block        = var.tokyo_spoke_private_subnet_cidr[0]
  availability_zone = data.aws_availability_zones.tokyo.names[0]

  tags = {
    Name = "${var.tokyo_spoke_prefix}-private-subnet01-${var.tokyo_spoke_region}"
  }
}


resource "aws_route_table" "tokyo_spoke_private_rtb01" {
  provider = aws.tokyo
  vpc_id   = aws_vpc.tokyo_spoke_vpc.id

  tags = {
    Name = "${var.tokyo_spoke_prefix}-private-rtb01"
  }
}


resource "aws_route_table_association" "tokyo_spoke_private_subnet01_association" {
  provider       = aws.tokyo
  subnet_id      = aws_subnet.tokyo_spoke_private_subnet01.id
  route_table_id = aws_route_table.tokyo_spoke_private_rtb01.id
}