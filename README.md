# AWS Lab: Multi-Region Hub-Spoke Architecture with S3 Interface Endpoint and Route 53 Private Hosted Zones

## 1. Project Overview

This lab demonstrates a multi-region AWS Hub-Spoke architecture using Terraform.

The **Singapore Hub VPC** acts as a shared hub for both Singapore and Tokyo Spoke VPCs. It provides a shared S3 Interface Endpoint for downloading the SSM Agent package.

The Tokyo Hub VPC provides SSM Interface Endpoints for the Tokyo Spoke EC2 instance to communicate with AWS Systems Manager.

## 2. Architecture Components
![AWS Lab Architecture](docs/architecture.png)

| Region | VPC | CIDR | Purpose |
|---|---|---|---|
| Singapore | Singapore Hub | `10.1.0.0/16` | Shared Hub and VPC Endpoints |
| Singapore | Singapore Spoke | `10.2.0.0/16` | Private EC2 |
| Tokyo | Tokyo Hub | `172.16.0.0/16` | SSM VPC Endpoints |
| Tokyo | Tokyo Spoke | `172.17.0.0/16` | Private EC2 |


| Component | Description |
|---|---|
| VPC Peering | Connects Hub and Spoke VPCs |
| S3 Interface Endpoint | Provides private access to Amazon S3 |
| SSM Interface Endpoint | Connects EC2 instances to Systems Manager |
| SSM Messages Endpoint | Handles SSM session messaging |
| EC2 Messages Endpoint | Supports SSM communication |
| Route 53 Private Hosted Zone | Provides private DNS resolution |
| Security Groups | Controls HTTPS traffic to VPC Endpoints |
| IAM Instance Profile | Allows EC2 instances to communicate with Systems Manager |

## 3. Main Traffic Flows

### Flow 1: Tokyo Spoke → Singapore Hub → Amazon S3

Purpose: Download the SSM Agent package from the Singapore S3 bucket.

1. Tokyo Spoke EC2 sends an HTTPS request to the S3 endpoint DNS name.
2. Route 53 Private Hosted Zone resolves the S3 DNS name to the Singapore Hub S3 Interface Endpoint.
3. Traffic travels through Cross-Region VPC Peering.
4. Singapore Hub Endpoint Security Group allows HTTPS (443) from Tokyo Spoke.
5. The SSM Agent package is downloaded from Amazon S3.

### Flow 2: Singapore Spoke → Singapore Hub

Purpose: Connect the Singapore Spoke EC2 instance to AWS Systems Manager.

1. Singapore Spoke EC2 uses the Singapore Hub SSM Interface Endpoints.
2. Private DNS resolves the SSM endpoint names.
3. Traffic travels through VPC Peering.
4. Singapore Hub Endpoint Security Group allows HTTPS (443) from Singapore Spoke.

### Flow 3: Tokyo Spoke → Tokyo Hub

Purpose: Connect the Tokyo Spoke EC2 instance to AWS Systems Manager.

1. Tokyo Spoke EC2 uses the Tokyo Hub SSM Interface Endpoints.
2. Private DNS resolves the Tokyo SSM endpoint names.
3. Traffic travels through VPC Peering.
4. Tokyo Hub Endpoint Security Group allows HTTPS (443) from Tokyo Spoke.

## 4. Why Use Route 53 Private Hosted Zones?

Route 53 Private Hosted Zones (PHZ) are used to manage private DNS resolution inside associated VPCs.

In this lab, custom Private Hosted Zones are used to resolve AWS service DNS names to the shared Interface Endpoint private IP addresses.

For example:

```text
s3.ap-southeast-1.amazonaws.com
```

When an EC2 instance requests this DNS name, the Private Hosted Zone resolves it to the Singapore Hub S3 Interface Endpoint instead of using the normal public DNS resolution path.

### Why Set `private_dns_enabled = false`?

When using custom Route 53 Private Hosted Zones to manage endpoint DNS, the VPC Endpoint's automatic Private DNS feature is disabled.

This avoids conflicts between AWS-managed endpoint Private DNS and the custom Private Hosted Zone records.

**Important Configuration:**

```hcl
resource "aws_vpc_endpoint" "s3_interface" {
  vpc_id              = aws_vpc.singapore_hub_vpc.id
  service_name        = "com.amazonaws.ap-southeast-1.s3"
  vpc_endpoint_type   = "Interface"

  subnet_ids          = [
    aws_subnet.singapore_hub_private_subnet01.id
  ]

  security_group_ids  = [
    aws_security_group.singapore_hub_sg.id
  ]

  private_dns_enabled = false
}
```

The custom Private Hosted Zone is then associated with the VPCs that need to resolve the endpoint DNS name.

**DNS Resolution Flow:**

```text
EC2 Instance
     |
     v
Route 53 Private Hosted Zone
     |
     v
Custom DNS Record
     |
     v
Singapore Hub S3 Interface Endpoint
     |
     v
Amazon S3
```

## 5. Route 53 Private Hosted Zone Association

| Private Hosted Zone | Associated VPCs |
|---|---|
| `s3.ap-southeast-1.amazonaws.com` | Singapore Hub, Singapore Spoke, Tokyo Spoke |
| `ssm.ap-southeast-1.amazonaws.com` | Singapore Hub, Singapore Spoke |
| `ssmmessages.ap-southeast-1.amazonaws.com` | Singapore Hub, Singapore Spoke |
| `ec2messages.ap-southeast-1.amazonaws.com` | Singapore Hub, Singapore Spoke |
| `ssm.ap-northeast-1.amazonaws.com` | Tokyo Hub, Tokyo Spoke |
| `ssmmessages.ap-northeast-1.amazonaws.com` | Tokyo Hub, Tokyo Spoke |
| `ec2messages.ap-northeast-1.amazonaws.com` | Tokyo Hub, Tokyo Spoke |

## 6. Security Group Summary

| Security Group | Inbound Rules | Outbound Rules |
|---|---|---|
| `sg-hub-endpoint-sg` (Singapore Hub) | HTTPS (443) from `10.2.0.0/16` and `172.17.0.0/16` | Required endpoint traffic |
| `sg-tokyo-hub-endpoint-sg` (Tokyo Hub) | HTTPS (443) from `172.17.0.0/16` | Required endpoint traffic |
| `sg-spoke-sg` (Singapore Spoke EC2) | Application ports if required | HTTPS (443) |
| `sg-tokyo-spoke-sg` (Tokyo Spoke EC2) | Application ports if required | HTTPS (443) |

Security Groups are stateful, so return traffic for allowed connections does not require separate inbound rules.

## 7. VPC Peering Connections

| VPC Peering | Purpose |
|---|---|
| Singapore Hub ↔ Singapore Spoke | Singapore Spoke access to Singapore Hub Endpoints |
| Tokyo Hub ↔ Tokyo Spoke | Tokyo Spoke access to Tokyo Hub SSM Endpoints |
| Singapore Hub ↔ Tokyo Spoke | Tokyo Spoke access to Singapore Hub S3 Endpoint |

**Important:** VPC Peering is not transitive. Tokyo Spoke must have a direct VPC Peering connection with Singapore Hub to access the Singapore Hub S3 Interface Endpoint.

The route tables on both sides must contain the appropriate destination CIDR routes.


## 8. Verification Commands

Use the following commands to verify VPC Peering, DNS resolution, endpoint connectivity, and SSM Agent status.

### 8.1 Verify VPC Peering Connections

```bash
aws ec2 describe-vpc-peering-connections \
  --query "VpcPeeringConnections[*].[VpcPeeringConnectionId,Status.Code,RequesterVpcInfo.VpcId,AccepterVpcInfo.VpcId]" \
  --output table
```

### 8.2 Verify Route Table Routes

```bash
aws ec2 describe-route-tables \
  --query "RouteTables[*].Routes[*].[DestinationCidrBlock,GatewayId,State]" \
  --output table
```

### 8.3 Verify Private DNS Resolution

Run these commands from the Singapore Spoke and Tokyo Spoke EC2 instances.

**Singapore S3 Endpoint DNS:**

```bash
nslookup s3.ap-southeast-1.amazonaws.com
```

**Singapore SSM Endpoint DNS:**

```bash
nslookup ssm.ap-southeast-1.amazonaws.com
nslookup ssmmessages.ap-southeast-1.amazonaws.com
nslookup ec2messages.ap-southeast-1.amazonaws.com
```

**Tokyo SSM Endpoint DNS:**

```bash
nslookup ssm.ap-northeast-1.amazonaws.com
nslookup ssmmessages.ap-northeast-1.amazonaws.com
nslookup ec2messages.ap-northeast-1.amazonaws.com
```

### 8.4 Verify HTTPS Connectivity

```bash
curl -I https://s3.ap-southeast-1.amazonaws.com
```

```bash
curl -I https://ssm.ap-northeast-1.amazonaws.com
```

### 8.5 Verify SSM Agent Status

Run on each EC2 instance:

```bash
sudo systemctl status amazon-ssm-agent
```

Check SSM Agent logs:

```bash
sudo journalctl -u amazon-ssm-agent -n 50 --no-pager
```

### 8.6 Verify SSM Managed Instance Registration

```bash
aws ssm describe-instance-information \
  --query "InstanceInformationList[*].[InstanceId,PingStatus,PlatformName]" \
  --output table
```

### Expected Results

| Verification | Expected Result |
|---|---|
| VPC Peering | `active` |
| Route Table | Peering routes are `active` |
| Private DNS | Resolves to the expected private endpoint IP |
| HTTPS Connectivity | Endpoint is reachable |
| SSM Agent | `active (running)` |
| SSM Registration | `Online` |

**Note:** Run AWS CLI commands with credentials and permissions for the relevant AWS account and region. DNS resolution alone does not confirm endpoint connectivity. Verify the expected endpoint IPs and SSM connection status separately.


## 9. Important Notes

- Singapore Hub is the shared hub for Singapore Spoke and Tokyo Spoke S3 access.
- Custom Route 53 Private Hosted Zones manage endpoint DNS resolution.
- VPC Endpoints use `private_dns_enabled = false` when their DNS names are managed through custom Private Hosted Zones.
- Private Hosted Zone association and VPC Peering are separate configurations. Both must be configured correctly.
- Security Groups must allow HTTPS (443) from the appropriate Spoke CIDRs.
- Route tables must contain the required VPC Peering routes.
- Route 53 Resolver Inbound and Outbound Endpoints are not required for this lab because the EC2 instances use the default AWS VPC DNS Resolver.


## Hands On Documentation

**[View Full Lab Documentation on Notion] ( https://app.notion.com/p/Session-22-Nov-22-AWS-ssm-sessionmanager-without-vpc-endpoint-42b6800ec41c805cb3dddc2d39c471c2 )**
