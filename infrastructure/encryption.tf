resource "aws_kms_key" "platform" {
  description = "Encryption key for secure S3 data platform"

  customer_master_key_spec = "SYMMETRIC_DEFAULT"
  key_usage                = "ENCRYPT_DECRYPT"
  enable_key_rotation      = true
  deletion_window_in_days  = 7

  tags = {
    Name        = "Secure Data Platform Key"
    Project     = "S3 Security"
    Environment = "Development"
  }
}

resource "aws_kms_key_policy" "platform" {
  key_id = aws_kms_key.platform.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = concat(
      [
        {
          Sid    = "EnableIAMPermissions"
          Effect = "Allow"
          Principal = {
            AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
          }
          Action   = "kms:*"
          Resource = "*"
        }
      ],
      [
        for dept in local.departments : {
          Sid    = "Allow${title(dept)}Decrypt"
          Effect = "Allow"
          Principal = {
            AWS = aws_iam_role.department[dept].arn
          }
          Action   = "kms:Decrypt"
          Resource = "*"

          Condition = {
            StringEquals = {
              "kms:ViaService" = "s3.eu-central-1.amazonaws.com"
            }
            StringLike = {
              "kms:EncryptionContext:aws:s3:arn" = dept == "analytics" ? [
                "${aws_s3_bucket.platform.arn}/analytics/*",
                "${aws_s3_bucket.platform.arn}/sales/*"
                ] : [
                "${aws_s3_bucket.platform.arn}/${dept}/*"
              ]
            }
          }
        }
      ],
      [
        for dept in local.departments : {
          Sid    = "Allow${title(dept)}GenerateDataKey"
          Effect = "Allow"
          Principal = {
            AWS = aws_iam_role.department[dept].arn
          }
          Action   = "kms:GenerateDataKey"
          Resource = "*"

          Condition = {
            StringEquals = {
              "kms:ViaService" = "s3.eu-central-1.amazonaws.com"
            }
            StringLike = {
              "kms:EncryptionContext:aws:s3:arn" = "${aws_s3_bucket.platform.arn}/${dept}/*"
            }
          }
        }
      ]
    )
  })
}