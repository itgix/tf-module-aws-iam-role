# IAM Role that can be assumed by Terraform for cross account accesss 
resource "aws_iam_role" "default" {
  count = var.enabled ? 1 : 0
  name  = var.role_name

  # Terraform's "jsonencode" function converts a
  # Terraform expression result to valid JSON syntax.
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      merge(
        {
          Action    = "sts:AssumeRole"
          Effect    = "Allow"
          Sid       = ""
          Principal = var.principals
        },
        # Optional, e.g. trust an account root and limit it to one role with aws:PrincipalArn.
        # Unlike a role ARN in Principal, a role in a condition does not have to exist yet.
        length(var.conditions) > 0 ? { Condition = var.conditions } : {},
      ),
    ]
  })

  tags = {
    ManagedBy = "Terraform"
  }
}

resource "aws_iam_policy" "default" {
  for_each = var.enabled ? var.iam_policies : {}

  name   = each.value.name
  policy = each.value.policy
}

resource "aws_iam_role_policy_attachment" "default" {
  for_each = { for idx, policy in aws_iam_policy.default : idx => policy }

  role       = aws_iam_role.default[0].name
  policy_arn = each.value.arn
}