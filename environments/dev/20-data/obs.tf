resource "huaweicloud_obs_bucket" "files" {
  bucket        = var.files_bucket_name
  acl           = "private"
  storage_class = "STANDARD"
  versioning    = true
  multi_az      = true
  encryption    = true
  sse_algorithm = "AES256"

  lifecycle_rule {
    name    = "abort-multipart-incomplete"
    enabled = true

    abort_incomplete_multipart_upload {
      days = 7
    }
  }

  tags = merge(local.common_tags, { service = "files" })

  lifecycle {
    prevent_destroy = true
  }
}
