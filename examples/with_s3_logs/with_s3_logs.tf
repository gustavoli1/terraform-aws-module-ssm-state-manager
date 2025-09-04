# This example shows how to send the output of the association to an S3 bucket.
# It creates an S3 bucket and then configures the association to send its logs to that bucket.

provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "logs" {
  bucket = "my-ssm-association-logs-bucket"
}

module "ssm_association" {
  source = "../../"

  name          = "example-association-with-s3-logs"
  document_name = "AWS-RunShellScript"

  targets = [
    {
      key    = "InstanceIds"
      values = ["*"]
    }
  ]

  parameters = {
    commands = "echo 'Hello, World!'"
  }

  schedule_expression = "rate(30 minutes)"

  output_location = {
    s3_bucket_name = aws_s3_bucket.logs.bucket
    s3_key_prefix  = "ssm-logs"
  }
}