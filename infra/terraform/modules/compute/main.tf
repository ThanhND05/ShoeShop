variable "ami_id" { type = string }
variable "instance_type" { type = string }
variable "subnet_id" { type = string }
variable "security_group_id" { type = string }
variable "ssh_public_key" { type = string }
variable "instance_profile" {
  type    = string
  default = null
}
variable "machine_compatible" { type = bool }
resource "aws_key_pair" "lab" {
  key_name   = "shoeshop-lab"
  public_key = var.ssh_public_key
}
resource "aws_instance" "lab" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [var.security_group_id]
  key_name                    = aws_key_pair.lab.key_name
  associate_public_ip_address = true
  iam_instance_profile        = var.instance_profile
  root_block_device {
    volume_type           = "gp3"
    volume_size           = 30
    encrypted             = true
    delete_on_termination = true
  }
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
  }
  volume_tags = { Project = "shoeshop", Managed = "terraform" }
  tags        = { Name = "shoeshop-k3s" }
  lifecycle {
    precondition {
      condition     = var.machine_compatible
      error_message = "Select a Canonical x86_64 AMI and an allowed x86_64 instance with at least 4 GiB RAM."
    }
  }
}
output "public_ip" { value = aws_instance.lab.public_ip }
output "instance_id" { value = aws_instance.lab.id }
