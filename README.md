# Projet DevSecOps : Infrastructure Terraform Securisee

Ce projet montre comment deployer et securiser une infrastructure avec Terraform, Docker et GitHub Actions :
- **Durcissement (Hardening) :** Conteneur web Nginx en lecture seule (`read_only`), droits Linux restreints (`drop = ALL`) et isolation reseau.
- **Audit de securite Cloud (IaC) :** Chiffrement KMS, blocage d'acces public S3 et restriction de pare-feu.
- **Automatisation CI/CD :** Verification automatique avec Checkov a chaque `git push` via GitHub Actions.
