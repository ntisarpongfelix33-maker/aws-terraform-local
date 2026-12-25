output "vpc_id" {
  value = aws_vpc.main.id
}

output "data_bucket" {
  value = aws_s3_bucket.data.bucket
}

output "server_id" {
  value = aws_instance.server.id
}
