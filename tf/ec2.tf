data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}

resource "aws_instance" "backend" {
  ami                  = data.aws_ami.amazon_linux.id
  instance_type        = "t2.micro"
  iam_instance_profile = aws_iam_instance_profile.ec2_instance_profile.name
  user_data = templatefile("${path.module}/scripts/backend_user_data.sh", {
    code_bucket_name = aws_s3_bucket.code_bucket.bucket
    datadog_api_key  = var.datadog_api_key
    datadog_env      = var.datadog_env
    datadog_project  = var.datadog_service_prefix
    datadog_service  = "${var.datadog_service_prefix}-backend"
    datadog_site     = var.datadog_site
    deployment_hash  = data.archive_file.backend_zip.output_md5
  })
  vpc_security_group_ids      = [aws_security_group.backend_sg.id]
  subnet_id                   = aws_subnet.public.id
  associate_public_ip_address = true
  depends_on                  = [aws_s3_object.backend_zip]

  tags = {
    Name        = "lti-project-backend"
    Datadog     = "true"
    Environment = var.datadog_env
    Project     = var.datadog_service_prefix
    Service     = "${var.datadog_service_prefix}-backend"
  }
}
resource "aws_instance" "frontend" {
  ami                  = data.aws_ami.amazon_linux.id
  instance_type        = "t2.medium"
  iam_instance_profile = aws_iam_instance_profile.ec2_instance_profile.name
  user_data = templatefile("${path.module}/scripts/frontend_user_data.sh", {
    code_bucket_name = aws_s3_bucket.code_bucket.bucket
    datadog_api_key  = var.datadog_api_key
    datadog_env      = var.datadog_env
    datadog_project  = var.datadog_service_prefix
    datadog_service  = "${var.datadog_service_prefix}-frontend"
    datadog_site     = var.datadog_site
    deployment_hash  = data.archive_file.frontend_zip.output_md5
  })
  vpc_security_group_ids      = [aws_security_group.frontend_sg.id]
  subnet_id                   = aws_subnet.public.id
  associate_public_ip_address = true
  depends_on                  = [aws_s3_object.frontend_zip]

  tags = {
    Name        = "lti-project-frontend"
    Datadog     = "true"
    Environment = var.datadog_env
    Project     = var.datadog_service_prefix
    Service     = "${var.datadog_service_prefix}-frontend"
  }
}
