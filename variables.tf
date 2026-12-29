variable "enabled" {
  type        = bool
  default     = false
  description = "Enable or Disable the module."
}

variable "role_name" {
  type        = string
  description = "Name of the role"
}

variable "iam_policies" {
  type = map(object({
    name   = string
    policy = string
  }))
}

variable "principals" {
  type = map(any)
}

variable "conditions" {
  type        = map(map(any))
  default     = {}
  description = "Conditions of the trust policy statement, keyed by condition operator, e.g. { ArnEquals = { \"aws:PrincipalArn\" = \"arn:aws:iam::111111111111:role/name\" } }. Omitted when empty."
}
