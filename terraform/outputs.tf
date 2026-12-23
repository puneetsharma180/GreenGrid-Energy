output "instance_public_ip" { value = aws_instance.app.public_ip }
output "bucket_name" { value = aws_s3_bucket.artifacts.bucket }
output "vpc_id" { value = aws_vpc.main.id }
