resource "aws_kms_key" "cle_clinique" {
  description             = "Cle KMS de chiffrement des dossiers patients"
  deletion_window_in_days = 10
  enable_key_rotation     = true

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AutoriserAdminClinique"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::111122223333:root"
        }
        Action   = "kms:*"
        Resource = "*"
      }
    ]
  })
}

resource "aws_s3_bucket" "dossiers_patients" {
  #checkov:skip=CKV_AWS_144:Replication inter-region desactivee pour respecter la souverainete des donnees et le budget
  #checkov:skip=CKV_AWS_18:Logs d'acces geres par un autre systeme centralise
  #checkov:skip=CKV2_AWS_62:Notifications d'evenements non requises pour ce stockage
  #checkov:skip=CKV2_AWS_61:Conservation permanente requise pour les dossiers medicaux
  bucket = "clinique-horizon-dossiers-2026"
}

resource "aws_s3_bucket_public_access_block" "blocage_public" {
  bucket                  = aws_s3_bucket.dossiers_patients.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "versioning_dossiers" {
  bucket = aws_s3_bucket.dossiers_patients.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "chiffrement_dossiers" {
  bucket = aws_s3_bucket.dossiers_patients.id
  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.cle_clinique.arn
      sse_algorithm     = "aws:kms"
    }
  }
}

resource "aws_security_group" "sg_bdd" {
  #checkov:skip=CKV2_AWS_5:Groupe de securite modele destine a etre attache au module RDS
  name        = "acces_bdd_patients"
  description = "Pare-feu strict pour la base de donnees patients"

  ingress {
    description = "Acces PostgreSQL limite uniquement au reseau interne de la clinique"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }
}
