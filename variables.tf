variable "name" {
  description = "The name of the SSM association."
  type        = string
}

variable "targets" {
  description = "The targets for the association. Can be a list of instance IDs or a key-value map."
  type        = any
  default     = []
}

variable "document_name" {
  description = "The name of the SSM document to apply."
  type        = string
}

variable "parameters" {
  description = "The parameters for the SSM document."
  type        = map(string)
  default     = {}
}

variable "schedule_expression" {
  description = "A cron or rate expression that specifies when the association is applied to the target."
  type        = string
  default     = null

  validation {
    condition = var.schedule_expression == null ? true : can(regex("^rate\\(\\d+ (minute|minutes|hour|hours|day|days)\\)$", var.schedule_expression)) || can(regex("^cron\\(.*\\)$", var.schedule_expression))
    error_message = "The schedule_expression must be a valid rate or cron expression."
  }
}

variable "automation_target_parameter_name" {
  description = "The name of the parameter used as the target resource for the association."
  type        = string
  default     = null
}

variable "max_concurrency" {
  description = "The maximum number of targets that are allowed to run the association at the same time."
  type        = string
  default     = null

  validation {
    condition     = var.max_concurrency == null ? true : can(regex("^[1-9][0-9]*%?$", var.max_concurrency))
    error_message = "The max_concurrency must be a number between 1 and 7, or a percentage between 1% and 100%."
  }
}

variable "max_errors" {
  description = "The maximum number of errors that are allowed before the association stops sending commands to targets."
  type        = string
  default     = null

  validation {
    condition     = var.max_errors == null ? true : can(regex("^[0-9]+%?$", var.max_errors))
    error_message = "The max_errors must be a number, or a percentage."
  }
}


variable "output_location" {
  description = "An S3 bucket where you want to store the results of this association."
  type = object({
    s3_bucket_name = string
    s3_key_prefix  = optional(string)
  })
  default = null
}

variable "compliance_severity" {
  description = "The compliance severity for the association. Valid values are CRITICAL, HIGH, MEDIUM, LOW, INFORMATIONAL, UNSPECIFIED."
  type        = string
  default     = null

  validation {
    condition     = var.compliance_severity == null ? true : contains(["CRITICAL", "HIGH", "MEDIUM", "LOW", "INFORMATIONAL", "UNSPECIFIED"], var.compliance_severity)
    error_message = "The compliance_severity must be one of CRITICAL, HIGH, MEDIUM, LOW, INFORMATIONAL, or UNSPECIFIED."
  }
}
