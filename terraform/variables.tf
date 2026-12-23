variable "aws_region" { type = string; default = "ap-south-1" }
variable "project" { type = string; default = "greengrid" }
variable "team" { type = string; default = "training" }
variable "environment" { type = string; default = "sandbox" }
variable "instance_type" { type = string; default = "t3.micro" }
variable "ami_id" { type = string; description = "Approved Ubuntu AMI ID in your region" }
variable "ssh_public_key" { type = string; description = "Public SSH key content only" }
variable "admin_cidr" { type = string; description = "Your approved public IP /32 for SSH" }
