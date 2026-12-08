# Infrastructure de NexaNotes sur AWS (extrait pédagogique durci)
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "eu-west-3"
}

# Bucket des exports de notes
resource "aws_s3_bucket" "exports" {
  bucket = "nexanotes-exports-demo"

  # checkov:skip=CKV_AWS_18:Pas de bucket de logs dédié requis dans le cadre de ce TP
  # checkov:skip=CKV_AWS_144:Réplication inter-régions non requise pour cet exercice
  # checkov:skip=CKV2_AWS_61:Politique de cycle de vie non requise pour cet exercice
  # checkov:skip=CKV2_AWS_62:Notifications d'événements non requises pour cet exercice
}

resource "aws_s3_bucket_public_access_block" "exports" {
  bucket = aws_s3_bucket.exports.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "exports" {
  bucket = aws_s3_bucket.exports.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "exports" {
  bucket = aws_s3_bucket.exports.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
    # checkov:skip=CKV_AWS_145:Chiffrement AES256 retenu pour éviter une clé KMS dédiée dans le TP
  }
}

# Groupe de sécurité de la machine d'administration
resource "aws_security_group" "admin" {
  name        = "nexanotes-admin"
  description = "Acces administration restreint au reseau prive"

  # checkov:skip=CKV2_AWS_5:Ressource standalone d'exercice sans instance EC2 associée dans ce fichier

  ingress {
    description = "SSH restreint au reseau interne"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/8"]
  }

  egress {
    description = "Sortie HTTPS vers l'exterieur"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}