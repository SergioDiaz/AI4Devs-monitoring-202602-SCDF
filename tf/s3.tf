resource "aws_s3_bucket" "code_bucket" {
  bucket        = "${var.datadog_service_prefix}-code-${data.aws_caller_identity.current.account_id}-${var.aws_region}"
  force_destroy = true
}

resource "aws_s3_bucket_public_access_block" "code_bucket" {
  bucket = aws_s3_bucket.code_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

data "archive_file" "backend_zip" {
  type        = "zip"
  source_dir  = "${path.module}/../backend"
  output_path = "${path.module}/../backend.zip"

  excludes = [
    "node_modules",
    "node_modules/**",
    "dist",
    "dist/**",
    ".env"
  ]
}

data "archive_file" "frontend_zip" {
  type        = "zip"
  source_dir  = "${path.module}/../frontend"
  output_path = "${path.module}/../frontend.zip"

  excludes = [
    "node_modules",
    "node_modules/**",
    "build",
    "build/**",
    ".env"
  ]
}

resource "aws_s3_object" "backend_zip" {
  bucket = aws_s3_bucket.code_bucket.bucket
  key    = "backend.zip"
  source = data.archive_file.backend_zip.output_path
  etag   = data.archive_file.backend_zip.output_md5
}

resource "aws_s3_object" "frontend_zip" {
  bucket = aws_s3_bucket.code_bucket.bucket
  key    = "frontend.zip"
  source = data.archive_file.frontend_zip.output_path
  etag   = data.archive_file.frontend_zip.output_md5
}
