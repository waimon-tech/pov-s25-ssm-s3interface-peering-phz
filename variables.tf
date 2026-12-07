variable "singapore_region" {
  description = "The region where the resources are created."
  default     = "ap-southeast-1"
}

variable "tokyo_region" {
  description = "The region where the resources are created."
  default     = "ap-northeast-1"
}

variable "aws_instance_type" {
  description = "Specifies the AWS instance type."
  default     = "t3.micro"
}

#############################################################
# singapore_hub VPC Variables
#############################################################
variable "singapore_hub_region" {
  description = "The region where the resources are created."
  default     = "ap-southeast-1"
}

variable "singapore_hub_vpc_address_space" {
  description = "The CIDR block for the singapore_hub VPC."
  default     = "10.1.0.0/16"
}

variable "singapore_hub_prefix" {
  description = "The prefix for the singapore_hub resources."
  default     = "singapore_hub"
}

variable "singapore_hub_environment" {
  description = "The environment for the singapore_hub resources."
  default     = "dev"
}

variable "singapore_hub_private_subnet_cidr" {
  description = "The CIDR block for the singapore_hub private subnets."
  default     = ["10.1.1.0/24"]
}

#############################################################
# Singapore_spoke VPC Variables
#############################################################
variable "singapore_spoke_region" {
  description = "The region where the resources are created."
  default     = "ap-southeast-1"
}

variable "singapore_spoke_vpc_address_space" {
  description = "The CIDR block for the singapore_spoke VPC."
  default     = "10.2.0.0/16"
}

variable "singapore_spoke_prefix" {
  description = "The prefix for the singapore_spoke resources."
  default     = "singapore_spoke"
}

variable "singapore_spoke_environment" {
  description = "The environment for the singapore_spoke resources."
  default     = "dev"
}

variable "singapore_spoke_private_subnet_cidr" {
  description = "The CIDR block for the singapore_spoke private subnets."
  default     = ["10.2.1.0/24"]
}

#############################################################
# tokyo_hub VPC Variables
#############################################################
variable "tokyo_hub_region" {
  description = "The region where the resources are created."
  default     = "ap-northeast-1"
}

variable "tokyo_hub_vpc_address_space" {
  description = "The CIDR block for the tokyo_hub VPC."
  default     = "172.16.0.0/16"
}

variable "tokyo_hub_prefix" {
  description = "The prefix for the tokyo_hub resources."
  default     = "tokyo_hub"
}

variable "tokyo_hub_environment" {
  description = "The environment for the tokyo_hub resources."
  default     = "dev"
}

variable "tokyo_hub_private_subnet_cidr" {
  description = "The CIDR block for the tokyo_hub private subnets."
  default     = ["172.16.1.0/24"]
}

#############################################################
# tokyo_spoke VPC Variables
#############################################################
variable "tokyo_spoke_region" {
  description = "The region where the resources are created."
  default     = "ap-northeast-1"
}

variable "tokyo_spoke_vpc_address_space" {
  description = "The CIDR block for the tokyo_spoke VPC."
  default     = "172.17.0.0/16"
}

variable "tokyo_spoke_prefix" {
  description = "The prefix for the tokyo_spoke resources."
  default     = "tokyo_spoke"
}

variable "tokyo_spoke_environment" {
  description = "The environment for the tokyo_spoke resources."
  default     = "dev"
}

variable "tokyo_spoke_private_subnet_cidr" {
  description = "The CIDR block for the tokyo_spoke private subnets."
  default     = ["172.17.1.0/24"]
}
