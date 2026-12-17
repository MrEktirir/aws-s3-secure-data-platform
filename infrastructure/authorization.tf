resource "aws_iam_role_policy" "department" {
  for_each = local.departments

  name = "s3-${each.key}-access"
  role = aws_iam_role.department[each.key].id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "ListDepartmentObjects"
        Effect = "Allow"
        Action = "s3:ListBucket"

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
        Action = "s3:PutObject"

        Resource = "${aws_s3_access_point.department[each.key].arn}/object/${each.key}/*"
      }
    ]
  })
}