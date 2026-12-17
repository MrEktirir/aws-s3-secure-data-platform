resource "random_id" "bucket_suffix" {
  byte_length = 4
}

resource "aws_s3_bucket" "platform" {
  bucket = "secure-data-platform-${random_id.bucket_suffix.hex}"

  tags = {
    Name        = "Secure Data Platform"
    Project     = "S3 Security"
    Environment = "Development"
  }
}