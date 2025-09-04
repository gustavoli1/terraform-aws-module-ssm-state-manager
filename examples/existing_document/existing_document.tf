# This example shows how to use an existing SSM document in an association.
# You need to replace 'YOUR_EXISTING_DOCUMENT_NAME' with the name of your own SSM document.
# You can also add parameters for your document if needed.

provider "aws" {
  region = "us-east-1"
}

module "ssm_association" {
  source = "../../"

  name          = "example-association-existing-document"
  document_name = "YOUR_EXISTING_DOCUMENT_NAME" // TODO: Replace with your document name

  targets = [
    {
      key    = "InstanceIds"
      values = ["*"]
    }
  ]

  // parameters = { ... } // TODO: Add parameters for your document if needed

  schedule_expression = "rate(30 minutes)"
}