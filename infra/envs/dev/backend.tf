# バケット名はアカウント ID を含むため、backend.hcl（Git 管理外）で渡す
#   terraform init -backend-config=backend.hcl
terraform {
  backend "s3" {
    key          = "dev/terraform.tfstate"
    region       = "ap-northeast-1"
    encrypt      = true
    use_lockfile = true
  }
}
