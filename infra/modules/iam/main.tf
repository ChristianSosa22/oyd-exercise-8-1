# ── App Server (EC2) ──────────────────────────────────────────────────────────

#create the role for the app server EC2 instances
resource "aws_iam_role" "app_server" {
  name = "app-server-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

#assign policies to the role created above
resource "aws_iam_policy" "app_server" {
  name = "app-server-s3-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "s3:GetObject",
        "s3:PutObject",
        "s3:DeleteObject",
        "s3:ListBucket",
      ]
      Resource = [
        var.s3_bucket_arn,
        "${var.s3_bucket_arn}/*",
      ]
    }]
  })
}

resource "aws_iam_role_policy_attachment" "app_server" {
  role       = aws_iam_role.app_server.name
  policy_arn = aws_iam_policy.app_server.arn
}

resource "aws_iam_instance_profile" "app_server" {
  name = "app-server-instance-profile"
  role = aws_iam_role.app_server.name
}

# ── Job Processor (Lambda) ────────────────────────────────────────────────────

resource "aws_iam_role" "job_processor" {
  name = "job-processor-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_policy" "job_processor" {
  name = "job-processor-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "sqs:ReceiveMessage",
          "sqs:DeleteMessage",
          "sqs:GetQueueAttributes",
        ]
        Resource = [var.sqs_queue_arn]
      },
      {
        Effect   = "Allow"
        Action   = ["s3:PutObject"]
        Resource = ["${var.s3_bucket_arn}/results/*"]
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "job_processor" {
  role       = aws_iam_role.job_processor.name
  policy_arn = aws_iam_policy.job_processor.arn
}