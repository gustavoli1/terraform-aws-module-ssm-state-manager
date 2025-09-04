# This example shows how to create an SSM association with more advanced options.
# It targets instances with a specific tag, runs a shell script, and sets values for max_concurrency, max_errors, and compliance_severity.

provider "aws" {
  region = "us-east-1"
}

module "ssm_association" {
  source = "../../"

  name          = "example-association"
  document_name = "AWS-RunShellScript"

  targets = [
  	{
    		key    = "tag:Teste"
    		values = ["Teste"]
  	}
  ]

  parameters = {
    commands = "echo 'Hello, World!'"
  }
  
  max_concurrency = "10%"
  
  max_errors = "3"
  
  compliance_severity = "LOW"
  

  schedule_expression = "rate(30 minutes)"
}
