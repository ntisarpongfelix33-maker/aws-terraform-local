# AWS publishes the id of its newest Amazon Linux 2023 image here.
data "aws_ssm_parameter" "amazon_linux" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_instance" "server" {
  ami                    = nonsensitive(data.aws_ssm_parameter.amazon_linux.value)
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.web.id]
  iam_instance_profile   = aws_iam_instance_profile.server.name

  user_data = templatefile("${path.module}/startup.sh.tftpl", {
    image  = var.container_image
    bucket = aws_s3_bucket.data.bucket
  })
  user_data_replace_on_change = true

  # Require IMDSv2, which protects the server's temporary keys.
  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted = true
  }

  # A newer image must not replace a running server by surprise.
  lifecycle {
    ignore_changes = [ami]
  }

  tags = { Name = "${var.project}-server" }
}
