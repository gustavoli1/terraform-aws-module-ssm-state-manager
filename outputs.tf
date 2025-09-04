output "association_id" {
  description = "The ID of the SSM association."
  value       = aws_ssm_association.this.id
}
