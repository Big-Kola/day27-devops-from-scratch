terraform {
  backend "s3" {
    bucket = "big-kola-day27-terraform-state"
    key    = "day27/dev/terraform.tfstate"
    region = "us-east-2"
  }
}