#############################################################
# Peering singapore_spoke and singapore_hub 
#############################################################
resource "aws_vpc_peering_connection" "singapore_spoke_peering_singapore_hub" {
  provider    = aws.singapore
  vpc_id      = aws_vpc.singapore_spoke_vpc.id
  peer_vpc_id = aws_vpc.singapore_hub_vpc.id
  auto_accept = true

  accepter {
    allow_remote_vpc_dns_resolution = true
  }

  requester {
    allow_remote_vpc_dns_resolution = true
  }

  tags = {
    Name = "singapore-spoke-to-singapore-hub"
  }
}

resource "aws_route" "singapore_spoke_to_singapore_hub" {
  provider                  = aws.singapore
  route_table_id            = aws_route_table.singapore_spoke_private_rtb01.id
  destination_cidr_block    = var.singapore_hub_vpc_address_space
  vpc_peering_connection_id = aws_vpc_peering_connection.singapore_spoke_peering_singapore_hub.id
}

resource "aws_route" "singapore_hub_to_singapore_spoke" {
  provider                  = aws.singapore
  route_table_id            = aws_route_table.singapore_hub_private_rtb01.id
  destination_cidr_block    = var.singapore_spoke_vpc_address_space
  vpc_peering_connection_id = aws_vpc_peering_connection.singapore_spoke_peering_singapore_hub.id
}


#############################################################
# Peering tokyo_spoke and tokyo_hub 
#############################################################
resource "aws_vpc_peering_connection" "tokyo_spoke_peering_tokyo_hub" {
  provider    = aws.tokyo
  vpc_id      = aws_vpc.tokyo_spoke_vpc.id
  peer_vpc_id = aws_vpc.tokyo_hub_vpc.id
  auto_accept = true

  accepter {
    allow_remote_vpc_dns_resolution = true
  }

  requester {
    allow_remote_vpc_dns_resolution = true
  }

  tags = {
    Name = "tokyo-spoke-to-tokyo-hub"
  }
}

resource "aws_route" "tokyo_spoke_to_tokyo_hub" {
  provider                  = aws.tokyo
  route_table_id            = aws_route_table.tokyo_spoke_private_rtb01.id
  destination_cidr_block    = var.tokyo_hub_vpc_address_space
  vpc_peering_connection_id = aws_vpc_peering_connection.tokyo_spoke_peering_tokyo_hub.id
}

resource "aws_route" "tokyo_hub_to_tokyo_spoke" {
  provider                  = aws.tokyo
  route_table_id            = aws_route_table.tokyo_hub_private_rtb01.id
  destination_cidr_block    = var.tokyo_spoke_vpc_address_space
  vpc_peering_connection_id = aws_vpc_peering_connection.tokyo_spoke_peering_tokyo_hub.id
}


# #############################################################
# # tokyo_spoke -> singapore_hub CROSS-REGION VPC PEERING
# #############################################################
data "aws_caller_identity" "current" {
  provider = aws.tokyo
}

resource "aws_vpc_peering_connection" "tokyo_spoke_to_singapore_hub" {
  provider = aws.tokyo

  vpc_id        = aws_vpc.tokyo_spoke_vpc.id
  peer_vpc_id   = aws_vpc.singapore_hub_vpc.id
  peer_owner_id = data.aws_caller_identity.current.account_id

  peer_region = "ap-southeast-1"

  auto_accept = false

  tags = {
    Name = "tokyo-spoke-to-singapore-hub"
  }
}

resource "aws_vpc_peering_connection_accepter" "singapore_hub" {
  provider = aws.singapore

  vpc_peering_connection_id = (
    aws_vpc_peering_connection
    .tokyo_spoke_to_singapore_hub.id
  )

  auto_accept = true

  tags = {
    Name = "singapore-hub-accept-tokyo-spoke"
  }
}

resource "aws_route" "tokyo_spoke_to_singapore_hub" {
  provider = aws.tokyo

  route_table_id = aws_route_table.tokyo_spoke_private_rtb01.id

  destination_cidr_block = aws_vpc.singapore_hub_vpc.cidr_block

  vpc_peering_connection_id = (
    aws_vpc_peering_connection
    .tokyo_spoke_to_singapore_hub.id
  )
}

resource "aws_route" "singapore_hub_to_tokyo_spoke" {
  provider = aws.singapore

  route_table_id = aws_route_table.singapore_hub_private_rtb01.id

  destination_cidr_block = aws_vpc.tokyo_spoke_vpc.cidr_block

  vpc_peering_connection_id = (
    aws_vpc_peering_connection_accepter.singapore_hub.id
  )
}