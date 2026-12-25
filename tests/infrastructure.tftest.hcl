# Run with: terraform test
# Creates everything in the emulator, checks it, then destroys it again.

run "creates_secure_infrastructure" {
  command = apply

  assert {
    condition     = aws_s3_bucket_public_access_block.data.restrict_public_buckets
    error_message = "The data bucket must not be public."
  }

  assert {
    condition     = aws_s3_bucket_versioning.data.versioning_configuration[0].status == "Enabled"
    error_message = "The data bucket must keep old versions."
  }

  assert {
    condition     = alltrue([for rule in aws_security_group.web.ingress : rule.from_port == 80 && rule.to_port == 80])
    error_message = "Only port 80 may be open."
  }

  assert {
    condition     = aws_instance.server.metadata_options[0].http_tokens == "required"
    error_message = "The server must require IMDSv2."
  }

  assert {
    condition     = aws_subnet.public.vpc_id == output.vpc_id && aws_instance.server.subnet_id == aws_subnet.public.id
    error_message = "The server must run in the public subnet of this VPC."
  }
}

run "rejects_invalid_project_name" {
  command = plan

  variables {
    project = "Not Valid"
  }

  expect_failures = [var.project]
}
