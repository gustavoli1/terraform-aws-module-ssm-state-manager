# 🚀 AWS SSM State Manager Terraform Module

This Terraform module provides a robust and flexible way to create and manage AWS Systems Manager (SSM) associations. It allows you to manage the state of your instances by applying SSM documents to a set of targets.

## ✨ Features

- **Flexible Targeting**: Target instances by instance IDs, tags, or resource groups.
- **Document Support**: Use existing SSM documents (both public and private) or create new ones within your Terraform configuration.
- **Scheduled Execution**: Define a schedule for when the association is applied using cron or rate expressions.
- **Execution Control**: Control the number of concurrent executions and set error thresholds.
- **Output Logging**: Configure the module to send the output of the association to an S3 bucket for logging and auditing.
- **Custom Parameters**: Pass parameters to your SSM documents.
- **Input Validation**: The module includes validation for some of the input variables to help you avoid common errors.

## Usage

```hcl
module "ssm_association" {
  source = "./aws-ssm-state-manager"

  name          = "example-association"
  document_name = "AWS-RunShellScript"

  targets = [
    {
      key    = "InstanceIds"
      values = ["i-0123456789abcdef0"]
    }
  ]

  parameters = {
    commands = "echo 'Hello, World!'"
  }

  schedule_expression = "cron(0 2 ? * SUN *)"
}
```

## 🗓️ Schedule Expressions

The `schedule_expression` argument accepts both `rate` and `cron` expressions.

### Rate Expressions

Rate expressions are simpler and are in the format `rate(value unit)`.

- `rate(30 minutes)`: Runs every 30 minutes.
- `rate(1 hour)`: Runs every hour.
- `rate(2 hours)`: Runs every 2 hours.

### Cron Expressions

Cron expressions are more flexible and use the format `cron(minutes hours day-of-month month day-of-week year)`.

- `cron(0 2 ? * SUN *)`: Runs at 2:00 AM (UTC) every Sunday.
- `cron(0 10 * * ? *)`: Runs at 10:00 AM (UTC) every day.
- `cron(0 8 1 * ? *)`: Runs at 8:00 AM (UTC) on the first day of every month.

## 🎯 Targeting

The `targets` variable allows you to specify the targets for the association. It is a list of maps, where each map has a `key` and a `values` list.

Here are the supported keys for targeting:

- **`InstanceIds`**: Target specific instances by their IDs.
  ```hcl
  targets = [
    {
      key    = "InstanceIds"
      values = ["i-0123456789abcdef0", "i-0a1b2c3d4e5f67890"]
    }
  ]
  ```
  You can also use `"*"` to target all instances in the account and region.

- **`tag:<tag-key>`**: Target instances based on a specific tag.
  ```hcl
  targets = [
    {
      key    = "tag:Environment"
      values = ["Production"]
    }
  ]
  ```

- **`ResourceGroup`**: Target all resources in an AWS Resource Group.
  ```hcl
  targets = [
    {
      key    = "ResourceGroup"
      values = ["my-resource-group-name"]
    }
  ]
  ```

- **`ParameterValues`**: Target based on the values of Systems Manager parameters.
  ```hcl
  targets = [
    {
      key    = "ParameterValues"
      values = ["{{ssm:parameter-name}}"]
    }
  ]
  ```

## 🛡️ Compliance Severity

The `compliance_severity` argument allows you to specify the compliance severity level for the association. This helps in categorizing and reporting the compliance status of your instances based on the association's execution.

**Valid values are:**

- `CRITICAL`
- `HIGH`
- `MEDIUM`
- `LOW`
- `INFORMATIONAL`
- `UNSPECIFIED`

**Example Usage:**

```hcl
module "ssm_association" {
  source = "./aws-ssm-state-manager"

  # ... other parameters ...

  compliance_severity = "HIGH"
}
```

## ⚡ Concurrency and Error Control

You can control the number of concurrent executions and set error thresholds for your associations.

- **`max_concurrency`**: The maximum number of targets that can run the association at the same time. You can specify this as a number of instances or as a percentage of the total number of instances.
- **`max_errors`**: The maximum number of errors that are allowed before the association stops sending commands to targets. You can specify this as a number of errors or as a percentage of the total number of targets.

### `max_concurrency` Examples

**Example: Using a fixed number of instances**

This will run the association on a maximum of 2 instances at the same time.

```hcl
module "ssm_association" {
  source = "./aws-ssm-state-manager"

  # ... other parameters ...

  max_concurrency = "2"
}
```

**Example: Using a percentage of instances**

This will run the association on a maximum of 20% of the targeted instances at the same time.

```hcl
module "ssm_association" {
  source = "./aws-ssm-state-manager"

  # ... other parameters ...

  max_concurrency = "20%"
}
```

## 📚 Examples

This module includes several examples in the `examples` directory to help you get started quickly. These examples cover common use cases like:

- `examples/basic/basic.tf`: Basic usage of the module.
- `examples/existing_document/existing_document.tf`: Using an existing SSM document.
- `examples/custom_document/custom_document.tf`: Creating a new SSM document and using it.
- `examples/with_s3_logs/with_s3_logs.tf`: Sending logs to an S3 bucket.
- `examples/full_example/full_example.tf`: A comprehensive example with all features enabled.

## 🚨 Breaking Changes

### v6.11.0
- The `schedule_offset` parameter has been removed and is no longer directly supported in version v6.11.0 of the AWS provider. This change was made to align with the provider's updates. If you need to offset your schedule, you should now handle this within your `schedule_expression` (e.g., by adjusting the cron expression).

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|:----:|:-----:|:-----:|
| name | The name of the SSM association. | `string` | n/a | yes |
| targets | The targets for the association. Can be a list of instance IDs or a key-value map. | `any` | `[]` | no |
| document_name | The name of the SSM document to apply. | `string` | n/a | yes |
| parameters | The parameters for the SSM document. | `map(string)` | `{}` | no |
| schedule_expression | A cron or rate expression that specifies when the association is applied to the target. | `string` | `null` | no |
| automation_target_parameter_name | The name of the parameter used as the target resource for the association. | `string` | `null` | no |
| max_concurrency | The maximum number of targets that are allowed to run the association at the same time. Can be a number of instances or a percentage of the total number of instances. | `string` | `null` | no |
| max_errors | The maximum number of errors that are allowed before the association stops sending commands to targets. | `string` | `null` | no |
| output_location | An S3 bucket where you want to store the results of this association. | `object({ s3_bucket_name = string, s3_key_prefix = optional(string) })` | `null` | no |
| compliance_severity | The compliance severity for the association. Valid values are CRITICAL, HIGH, MEDIUM, LOW, INFORMATIONAL, UNSPECIFIED. | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| association_id | The ID of the SSM association. |


## 👨‍💻 Authors

Module is maintained by [gustavoli1](https://github.com/gustavoli1).

---

## 🤝 Contributions

Feel free to open pull requests or report issues. All contributions are welcome! ❤️
