The Terraform module is used by the ITGix AWS Landing Zone - https://itgix.com/itgix-landing-zone/

# AWS IAM Role Terraform Module

This module creates an IAM role with custom inline policies and configurable trust relationships.

Part of the [ITGix AWS Landing Zone](https://itgix.com/itgix-landing-zone/).

## Resources Created

- IAM role with assume role policy
- IAM policies (inline)
- Policy attachments

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `enabled` | Enable or Disable the module | `bool` | `false` | no |
| `role_name` | Name of the role | `string` | — | yes |
| `iam_policies` | Map of IAM policies to create and attach | `map(object({name=string, policy=string}))` | — | yes |
| `principals` | Trust relationship principals | `map(any)` | — | yes |
| `conditions` | Conditions of the trust policy statement, keyed by condition operator. Omitted when empty | `map(map(any))` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| `iam_policy_arns` | Map of created IAM policy ARNs |

## Usage Example

```hcl
module "iam_role" {
  source = "path/to/tf-module-aws-iam-role"

  enabled   = true
  role_name = "my-custom-role"

  principals = {
    Service = ["lambda.amazonaws.com"]
  }

  iam_policies = {
    logs = {
      name   = "cloudwatch-logs"
      policy = jsonencode({
        Version = "2012-10-17"
        Statement = [{
          Effect   = "Allow"
          Action   = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"]
          Resource = "*"
        }]
      })
    }
  }
}
```

Trusting a role that may not exist yet: IAM rejects a trust policy whose `Principal` is a role ARN that does not exist (`MalformedPolicyDocument: Invalid principal`). Trust the account root and limit it to the role with a condition instead:

```hcl
  principals = {
    AWS = ["arn:aws:iam::111111111111:root"]
  }

  conditions = {
    ArnEquals = {
      "aws:PrincipalArn" = "arn:aws:iam::111111111111:role/my-pipeline-role"
    }
  }
```
