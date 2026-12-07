variable "owner" {
  type        = string
  description = "Owner tag to which the artifacts belong"
  default     = "wai"
}

variable "aws_singapore_region" {
  type        = string
  description = "AWS Region for image"
  default     = ""
}

variable "aws_tokyo_region" {
  type        = string
  description = "AWS Region for image"
  default     = ""
}

variable "aws_ireland_region" {
  type        = string
  description = "AWS Region for image"
  default     = ""
}

variable "aws_instance_type" {
  type        = string
  description = "Instance Type for Image"
  default     = "t3.micro"
}
