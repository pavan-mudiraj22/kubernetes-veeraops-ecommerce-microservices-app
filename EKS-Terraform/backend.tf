terraform {
  backend "s3" {
    bucket       = "eks-backend-terraform-rr"
    key          = "terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true
  }
}
