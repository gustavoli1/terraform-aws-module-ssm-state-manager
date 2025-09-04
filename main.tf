resource "aws_ssm_association" "this" {
  name                               = var.document_name
  association_name                   = var.name
  parameters                         = var.parameters
  schedule_expression                = var.schedule_expression
  automation_target_parameter_name   = var.automation_target_parameter_name
  max_concurrency                    = var.max_concurrency
  max_errors                         = var.max_errors
  compliance_severity                = var.compliance_severity

  dynamic "targets" {
    for_each = var.targets
    content {
      key    = targets.value.key
      values = targets.value.values
    }
  }

  dynamic "output_location" {
    for_each = var.output_location != null ? [var.output_location] : []
    content {
      s3_bucket_name = var.output_location.s3_bucket_name
      s3_key_prefix  = var.output_location.s3_key_prefix
    }
  }
}
