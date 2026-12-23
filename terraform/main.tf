locals { tags = { Project = var.project, Team = var.team, Environment = var.environment } }
resource "aws_vpc" "main" { cidr_block = "10.40.0.0/16"; enable_dns_hostnames = true; tags = merge(local.tags,{Name="${var.project}-vpc"}) }
resource "aws_subnet" "public" { vpc_id = aws_vpc.main.id; cidr_block = "10.40.1.0/24"; map_public_ip_on_launch = true; availability_zone = data.aws_availability_zones.available.names[0]; tags = merge(local.tags,{Name="${var.project}-subnet"}) }
data "aws_availability_zones" "available" { state = "available" }
resource "aws_internet_gateway" "igw" { vpc_id = aws_vpc.main.id; tags = local.tags }
resource "aws_route_table" "public" { vpc_id = aws_vpc.main.id; route { cidr_block = "0.0.0.0/0"; gateway_id = aws_internet_gateway.igw.id }; tags = local.tags }
resource "aws_route_table_association" "public" { subnet_id = aws_subnet.public.id; route_table_id = aws_route_table.public.id }
resource "aws_security_group" "app" {
 name = "${var.project}-app"; vpc_id = aws_vpc.main.id
 ingress { description="SSH approved IP"; from_port=22; to_port=22; protocol="tcp"; cidr_blocks=[var.admin_cidr] }
 ingress { description="Web demo"; from_port=80; to_port=80; protocol="tcp"; cidr_blocks=[var.admin_cidr] }
 egress { from_port=0; to_port=0; protocol="-1"; cidr_blocks=["0.0.0.0/0"] }
 tags = local.tags
}
resource "aws_key_pair" "deploy" { key_name = "${var.project}-key"; public_key = var.ssh_public_key; tags = local.tags }
resource "aws_instance" "app" {
 ami=var.ami_id; instance_type=var.instance_type; subnet_id=aws_subnet.public.id
 vpc_security_group_ids=[aws_security_group.app.id]; key_name=aws_key_pair.deploy.key_name
 root_block_device { volume_size=12; volume_type="gp3"; encrypted=true }
 metadata_options { http_tokens="required" }
 tags=merge(local.tags,{Name="${var.project}-app"})
}
resource "aws_s3_bucket" "artifacts" { bucket_prefix = "${var.project}-artifacts-"; tags=local.tags }
resource "aws_s3_bucket_public_access_block" "artifacts" { bucket=aws_s3_bucket.artifacts.id; block_public_acls=true; block_public_policy=true; ignore_public_acls=true; restrict_public_buckets=true }
resource "aws_s3_bucket_server_side_encryption_configuration" "artifacts" { bucket=aws_s3_bucket.artifacts.id; rule { apply_server_side_encryption_by_default { sse_algorithm="AES256" } } }
