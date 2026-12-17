resource "aws_s3_access_point" "department" {
  for_each = local.departments

  bucket = aws_s3_bucket.platform.id
  name   = "secure-platform-${each.key}"

  public_access_block_configuration {
    block_public_acls       = true
    block_public_policy     = true
    ignore_public_acls      = true
    restrict_public_buckets = true
  }
}

resource "aws_s3control_access_point_policy" "department" {
  for_each = local.departments

  access_point_arn = aws_s3_access_point.department[each.key].arn

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "ListDepartmentObjects"
        Effect = "Allow"

        Principal = {
          AWS = aws_iam_role.department[each.key].arn
        }

        Action   = "s3:ListBucket"
        Resource = aws_s3_access_point.department[each.key].arn

        Condition = {
          StringLike = {
            "s3:prefix" = each.key == "analytics" ? [
              "analytics/*",
              "sales/*"
              ] : [
              "${each.key}/*"
            ]
          }
        }
      },
      {
        Sid    = "ReadDepartmentObjects"
        Effect = "Allow"

        Principal = {
          AWS = aws_iam_role.department[each.key].arn
        }

        Action = "s3:GetObject"

        Resource = each.key == "analytics" ? [
          "${aws_s3_access_point.department[each.key].arn}/object/analytics/*",
          "${aws_s3_access_point.department[each.key].arn}/object/sales/*"
          ] : [
          "${aws_s3_access_point.department[each.key].arn}/object/${each.key}/*"
        ]
      },
      {
        Sid    = "WriteDepartmentObjects"
        Effect = "Allow"

        Principal = {
          AWS = aws_iam_role.department[each.key].arn
        }

        Action   = "s3:PutObject"
        Resource = "${aws_s3_access_point.department[each.key].arn}/object/${each.key}/*"
      }
    ]
  })
}