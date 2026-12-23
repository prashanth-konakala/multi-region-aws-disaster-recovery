# Data protection: S3 cross-region replication for objects, and an
# AWS Backup plan whose recovery points are copied to the secondary
# region. Database replication is engine-specific; see docs/architecture.md.

data "aws_caller_identity" "current" {
  provider = aws.primary
}

locals {
  bucket_primary   = "${var.name}-${var.environment}-${data.aws_caller_identity.current.account_id}-${var.primary_region}"
  bucket_secondary = "${var.name}-${var.environment}-${data.aws_caller_identity.current.account_id}-${var.secondary_region}"
}

resource "aws_s3_bucket" "primary" {
  provider = aws.primary
  bucket   = local.bucket_primary
  tags     = merge(var.tags, { Name = local.bucket_primary })
}

resource "aws_s3_bucket" "secondary" {
  provider = aws.secondary
  bucket   = local.bucket_secondary
  tags     = merge(var.tags, { Name = local.bucket_secondary })
}

resource "aws_s3_bucket_versioning" "primary" {
  provider = aws.primary
  bucket   = aws_s3_bucket.primary.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_versioning" "secondary" {
  provider = aws.secondary
  bucket   = aws_s3_bucket.secondary.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "primary" {
  provider                = aws.primary
  bucket                  = aws_s3_bucket.primary.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_public_access_block" "secondary" {
  provider                = aws.secondary
  bucket                  = aws_s3_bucket.secondary.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_iam_role" "replication" {
  provider = aws.primary
  name     = "${var.name}-${var.environment}-s3-replication"
  tags     = var.tags

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "s3.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "replication" {
  provider = aws.primary
  name     = "${var.name}-${var.environment}-s3-replication"
  role     = aws_iam_role.replication.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetReplicationConfiguration",
          "s3:ListBucket"
        ]
        Resource = [aws_s3_bucket.primary.arn]
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetObjectVersionForReplication",
          "s3:GetObjectVersionAcl",
          "s3:GetObjectVersionTagging"
        ]
        Resource = ["${aws_s3_bucket.primary.arn}/*"]
      },
      {
        Effect = "Allow"
        Action = [
          "s3:ReplicateObject",
          "s3:ReplicateDelete",
          "s3:ReplicateTags"
        ]
        Resource = ["${aws_s3_bucket.secondary.arn}/*"]
      }
    ]
  })
}

resource "aws_s3_bucket_replication_configuration" "primary" {
  provider   = aws.primary
  bucket     = aws_s3_bucket.primary.id
  role       = aws_iam_role.replication.arn
  depends_on = [aws_s3_bucket_versioning.primary, aws_s3_bucket_versioning.secondary]

  rule {
    id     = "replicate-all"
    status = "Enabled"

    filter {}

    destination {
      bucket        = aws_s3_bucket.secondary.arn
      storage_class = "STANDARD"
    }

    delete_marker_replication {
      status = "Enabled"
    }
  }
}

# --- AWS Backup with cross-region copy -------------------------------------

resource "aws_backup_vault" "primary" {
  provider = aws.primary
  name     = "${var.name}-${var.environment}-primary"
  tags     = var.tags
}

resource "aws_backup_vault" "secondary" {
  provider = aws.secondary
  name     = "${var.name}-${var.environment}-secondary"
  tags     = var.tags
}

resource "aws_iam_role" "backup" {
  provider = aws.primary
  name     = "${var.name}-${var.environment}-backup"
  tags     = var.tags

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "backup.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "backup" {
  provider   = aws.primary
  role       = aws_iam_role.backup.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
}

resource "aws_backup_plan" "this" {
  provider = aws.primary
  name     = "${var.name}-${var.environment}"
  tags     = var.tags

  rule {
    rule_name         = "daily-with-cross-region-copy"
    target_vault_name = aws_backup_vault.primary.name
    schedule          = "cron(0 5 * * ? *)" # daily 05:00 UTC

    lifecycle {
      delete_after = var.backup_retention_days
    }

    copy_action {
      destination_vault_arn = aws_backup_vault.secondary.arn

      lifecycle {
        delete_after = var.backup_retention_days
      }
    }
  }
}

resource "aws_backup_selection" "s3" {
  provider     = aws.primary
  name         = "${var.name}-${var.environment}-s3"
  plan_id      = aws_backup_plan.this.id
  iam_role_arn = aws_iam_role.backup.arn
  resources    = [aws_s3_bucket.primary.arn]
}
