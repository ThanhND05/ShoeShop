terraform {
  required_version = "= 1.17.1"
  backend "s3" {}
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "= 6.25.0"
    }
  }
}
variable "account_id" { type = string }
variable "ami_id" { type = string }
variable "instance_type" { type = string }
variable "admin_cidr" { type = string }
variable "availability_zone" {
  type = string
  validation {
    condition     = can(regex("^ap-southeast-2[a-z]$", var.availability_zone))
    error_message = "Select a Sydney zone that offers the chosen instance type."
  }
}
variable "ssh_public_key_file" { type = string }
variable "backup_instance_profile" {
  type    = string
  default = null
}
provider "aws" {
  region              = "ap-southeast-2"
  allowed_account_ids = [var.account_id]
  default_tags {
    tags = {
      Project = "shoeshop"
      Managed = "terraform"
    }
  }
}
data "aws_ami" "selected" {
  owners = ["099720109477"]
  filter {
    name   = "image-id"
    values = [var.ami_id]
  }
}
data "aws_ec2_instance_type" "selected" { instance_type = var.instance_type }
module "network" {
  source            = "../../modules/network"
  availability_zone = var.availability_zone
  admin_cidr        = var.admin_cidr
}
module "compute" {
  source             = "../../modules/compute"
  ami_id             = var.ami_id
  instance_type      = var.instance_type
  subnet_id          = module.network.subnet_id
  security_group_id  = module.network.security_group_id
  ssh_public_key     = file(pathexpand(var.ssh_public_key_file))
  instance_profile   = var.backup_instance_profile
  machine_compatible = data.aws_ami.selected.architecture == "x86_64" && contains(data.aws_ec2_instance_type.selected.supported_architectures, "x86_64") && data.aws_ec2_instance_type.selected.memory_size >= 4096
}
output "public_ip" { value = module.compute.public_ip }
output "instance_id" { value = module.compute.instance_id }
