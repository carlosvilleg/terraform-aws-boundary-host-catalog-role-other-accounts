
variable "assumed_role_name" {
	type = string
	description = "Name for IAM role to create to assume for Dynamic Boundary Host Catalog use"
	default = "boundary-host-catalog"
}

variable "worker_account_principal" {
	type = string
	description = "AWS account principal for the account running the workers that will run catalog discovery"
}

resource "aws_iam_role" "assumed-role" {
  name = var.assumed_role_name

  # Terraform's "jsonencode" function converts a
  # Terraform expression result to valid JSON syntax.
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          AWS = var.worker_account_principal
        }
      },
    ]
  })
}



data "aws_iam_policy_document" "host-catalog" {
  statement {
    effect    = "Allow"
    actions   = ["ec2:Describe*"]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "host-catalog" {
  name        = "boundary-host-catalog"
  description = "Allows boundary dynamic host catalog operations"
  policy      = data.aws_iam_policy_document.host-catalog.json
}

resource "aws_iam_role_policy_attachment" "assumed-role-attach" {
  role       = aws_iam_role.assumed-role.name
  policy_arn = aws_iam_policy.host-catalog.arn
}

output "assumed_role_arn" {
	value = aws_iam_role.assumed-role.arn
}

