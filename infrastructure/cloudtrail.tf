resource "aws_cloudtrail" "platform" {
  name           = local.audit_trail_name
  s3_bucket_name = aws_s3_bucket.audit.id

  include_global_service_events = false
  is_multi_region_trail         = false
  enable_logging                = true
  enable_log_file_validation    = true

  advanced_event_selector {
    name = "SecurePlatformS3DataEvents"

    field_selector {
      field  = "eventCategory"
      equals = ["Data"]
    }

    field_selector {
      field  = "resources.type"
      equals = ["AWS::S3::Object"]
    }

    field_selector {
      field = "resources.ARN"

      starts_with = concat(
        ["${aws_s3_bucket.platform.arn}/"],
        [
          for dept in local.departments :
          "${aws_s3_access_point.department[dept].arn}/object/"
        ]
      )
    }
  }

  tags = {
    Name        = "Secure Platform Audit Trail"
    Project     = "S3 Security"
    Environment = "Development"
  }

  depends_on = [
    aws_s3_bucket_policy.audit
  ]
}