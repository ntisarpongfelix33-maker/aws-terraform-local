# The server gets temporary keys through this role, so none are stored on it.
data "aws_iam_policy_document" "ec2_can_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "server" {
  name               = "${var.project}-server"
  assume_role_policy = data.aws_iam_policy_document.ec2_can_assume.json
}

# Least privilege: read this one bucket and nothing else.
data "aws_iam_policy_document" "read_data" {
  statement {
    actions   = ["s3:ListBucket"]
    resources = [aws_s3_bucket.data.arn]
  }
  statement {
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.data.arn}/*"]
  }
}

resource "aws_iam_role_policy" "read_data" {
  name   = "read-map-data"
  role   = aws_iam_role.server.id
  policy = data.aws_iam_policy_document.read_data.json
}

# Lets administrators open a shell through Session Manager, without SSH.
resource "aws_iam_role_policy_attachment" "session_manager" {
  role       = aws_iam_role.server.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "server" {
  name = "${var.project}-server"
  role = aws_iam_role.server.name
}
