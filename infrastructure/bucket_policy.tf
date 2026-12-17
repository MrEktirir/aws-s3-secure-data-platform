resource "aws_s3_bucket_policy" "platform" {
  bucket = aws_s3_bucket.platform.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = concat(
      [
        {
          Sid       = "DelegateToDepartmentAccessPoints"
          Effect    = "Allow"
          Principal = "*"

          Action = [
            "s3:ListBucket",
            "s3:GetObject",
            "s3:PutObject"
          ]

          Resource = [
            aws_s3_bucket.platform.arn,
            "${aws_s3_bucket.platform.arn}/*"
          ]

          Condition = {
            ArnEquals = {
              "s3:DataAccessPointArn" = [
                for dept in local.departments :
                aws_s3_access_point.department[dept].arn
              ]
            }
          }
        }
      ],
      [
        for dept in local.departments : {
          Sid       = "DenyUnauthorizedRead${title(dept)}"
          Effect    = "Deny"
          Principal = "*"
          Action    = "s3:GetObject"

          Resource = [
            for target in local.departments :
            "${aws_s3_bucket.platform.arn}/${target}/*"
            if target != dept && !(dept == "analytics" && target == "sales")
          ]

          Condition = {
            ArnEquals = {
              "aws:PrincipalArn" = aws_iam_role.department[dept].arn
            }
          }
        }
      ],
      [
        for dept in local.departments : {
          Sid       = "DenyUnauthorizedWrite${title(dept)}"
          Effect    = "Deny"
          Principal = "*"
          Action    = "s3:PutObject"

          Resource = [
            for target in local.departments :
            "${aws_s3_bucket.platform.arn}/${target}/*"
            if target != dept
          ]

          Condition = {
            ArnEquals = {
              "aws:PrincipalArn" = aws_iam_role.department[dept].arn
            }
          }
        }
      ]
    )
  })
}