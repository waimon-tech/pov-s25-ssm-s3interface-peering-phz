provider "aws" {
  alias  = "singapore"
  region = var.singapore_region
}

provider "aws" {
  alias  = "tokyo"
  region = var.tokyo_region
}