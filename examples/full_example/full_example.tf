# This is a comprehensive example that shows how to use all the features of the module.
# It creates a custom SSM document, an S3 bucket for logs, and an SSM association with all the parameters configured.

# Configure the AWS provider
provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket to store the association's output
resource "aws_s3_bucket" "logs" {
  bucket = "my-ssm-association-logs-bucket-full-example"
}

# Create a custom SSM document of type Automation
resource "aws_ssm_document" "this" {
  name          = "example-full-document"
  document_type = "Automation"
  content = jsonencode({
    schemaVersion = "0.3"
    description   = "Run a custom automation script"
    assumeRole    = "{{ AutomationAssumeRole }}"
    mainSteps = [
      {
        name   = "runScript"
        action = "aws:runShellScript"
        inputs = {
          runCommand = [
            "echo 'This is a full example'"
          ]
        }
      }
    ]
    parameters = {
      AutomationAssumeRole = {
        type        = "String"
        description = "(Optional) The ARN of the role that allows Automation to perform the actions on your behalf."
        default     = ""
      }
    }
  })
}

# Use the module to create an SSM association with all features enabled
module "ssm_association" {
  source = "../../"

  # The name of the association
  name          = "example-association-full"
  # The name of the custom SSM document to apply
  document_name = aws_ssm_document.this.name

  # Target all instances with the tag "Environment" set to "Production"
  targets = [
    {
      key    = "tag:Environment"
      values = ["Production"]
    }
  ]

  # Run the association at 2:00 AM (UTC) every Sunday
  schedule_expression = "cron(0 2 ? * SUN *)"

  # Allow the association to run on 50% of the targets at the same time
  max_concurrency = "50%"
  # Stop the association if more than 10% of the targets fail
  max_errors      = "10%"

  # Store the output of the association in the S3 bucket created above
  output_location = {
    s3_bucket_name = aws_s3_bucket.logs.bucket
    s3_key_prefix  = "ssm-logs-full"
  }

  # The name of the parameter used as the target resource for the association
  automation_target_parameter_name = "InstanceId"
}