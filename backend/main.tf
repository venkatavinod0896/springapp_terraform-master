resource "aws_s3_bucket" "terraform_state" {
  bucket = "github-terraform-bucket-0896"

   tags = {
    Name = "github-terraform-bucket-0896"
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_s3_bucket_versioning" "versioning" {
  bucket = aws_s3_bucket.terraform_state.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_dynamodb_table" "terraform_lock" {
  name         = "vegeta-terraform-remote-state-table-0896"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }
}