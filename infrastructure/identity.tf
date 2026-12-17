data "aws_caller_identity" "current" {}

locals {
  departments = toset([
    "sales",
    "finance",
    "hr",
    "analytics"
  ])
}

resource "aws_iam_role" "department" {
  for_each = local.departments

  name = "s3-secure-${each.key}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }

        Action = "sts:AssumeRole"

        Condition = {
          ArnLike = {
            "aws:PrincipalArn" = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/aws-reserved/sso.amazonaws.com/eu-central-1/AWSReservedSSO_EC2AnalyticsDeveloper_*"
          }
        }
      }
    ]
  })

  tags = {
    Project    = "S3 Security"
    Department = each.key
  }
}