output "bucket_name" {
  description = "Central data platform bucket name"
  value       = aws_s3_bucket.platform.bucket
}

output "bucket_arn" {
  description = "Central data platform bucket ARN"
  value       = aws_s3_bucket.platform.arn
}