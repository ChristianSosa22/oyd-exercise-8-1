variable "project" {
  type        = string
  description = "Project name"
}


variable "environment" {
  type        = string
  default     = "dev"
  description = "Environment name"
}

variable "s3_bucket_arn" {
  type        = string
  description = "ARN of the S3 bucket for media storage"
}

variable "sqs_queue_arn" {
  type        = string
  description = "ARN of the SQS queue for job processing"
}
