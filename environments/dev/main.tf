terraform {
  required_version = ">= 1.7"
  backend "s3" {}
  required_providers { aws = {source = "hashicorp/aws", version = "~> 5.0"} }
}
provider "aws" { region = var.aws_region }
variable "aws_region" { type = string }
variable "ami_id" { type = string }
variable "subnet_ids" { type = list(string) }
module "app" {
  source = "../../modules/app"
  environment = "dev"
  instance_count = 1
  instance_type = "t3.micro"
  ami_id = var.ami_id
  subnet_ids = var.subnet_ids
}
