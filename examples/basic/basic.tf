# This example shows how to create a basic SSM association using the module.
# It targets all instances in the region and runs a simple shell script every 30 minutes.

provider "aws" {
  region = "us-east-1"
}

module "ssm_association" {
  source = "../../"

  name          = "example-association-basic"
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
}