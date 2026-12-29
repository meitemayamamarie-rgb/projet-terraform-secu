resource "aws_s3_bucket" "dossiers_patients" {
  bucket = "clinique-horizon-dossiers-2026"
}

resource "aws_security_group" "sg_bdd" {
  name = "acces_bdd_patients"

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
