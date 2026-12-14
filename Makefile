# dev 環境の構築・削除
#   make up    : ECR 作成 → イメージ push → 全リソース作成
#   make down  : 全リソース削除（tfstate バケットは残る）
# 前提: infra/envs/dev に backend.hcl と terraform.tfvars を用意し、make init 済みであること

SHELL := bash
.SHELLFLAGS := -eu -o pipefail -c
.ONESHELL:

AWS_REGION ?= ap-northeast-1
TF_DIR     := infra/envs/dev
TF         := terraform -chdir=$(TF_DIR)
ECR_REPO   := quizforge-dev-app

# イメージタグ: コミット SHA。未コミットの変更がある場合は日時を付けて別タグにする（ECR は IMMUTABLE のため）
GIT_SHA   := $(shell git rev-parse --short HEAD)
GIT_DIRTY := $(shell git diff --quiet HEAD -- . ':!infra' ':!docs' || date +-dirty-%Y%m%d%H%M%S)
IMAGE_TAG ?= $(GIT_SHA)$(GIT_DIRTY)

TF_VARS := -var image_tag=$(IMAGE_TAG)

.PHONY: help init plan up down ecr image apply

help:
	@echo "make init   - terraform init（backend.hcl を使用）"
	@echo "make plan   - 変更内容の確認"
	@echo "make up     - 環境を構築（ecr → image → apply）"
	@echo "make down   - 環境を削除"
	@echo "IMAGE_TAG = $(IMAGE_TAG)"

init:
	$(TF) init -backend-config=backend.hcl

plan:
	$(TF) plan $(TF_VARS)

up:
	$(MAKE) ecr IMAGE_TAG=$(IMAGE_TAG)
	$(MAKE) image IMAGE_TAG=$(IMAGE_TAG)
	$(MAKE) apply IMAGE_TAG=$(IMAGE_TAG)

down:
	$(TF) destroy $(TF_VARS)

# 1. ECR リポジトリだけ先に作成
ecr:
	$(TF) apply $(TF_VARS) -target=module.ecr

# 2. イメージをビルドして ECR に push（同じタグが既にあればスキップ）
image:
	REPO_URI=$$(aws ecr describe-repositories --region $(AWS_REGION) \
	  --repository-names $(ECR_REPO) --query 'repositories[0].repositoryUri' --output text)
	if aws ecr describe-images --region $(AWS_REGION) --repository-name $(ECR_REPO) \
	     --image-ids imageTag=$(IMAGE_TAG) >/dev/null 2>&1; then
	  echo "Image $(IMAGE_TAG) already exists. Skip build."
	  exit 0
	fi
	aws ecr get-login-password --region $(AWS_REGION) \
	  | docker login --username AWS --password-stdin "$${REPO_URI%%/*}"
	docker build --platform linux/arm64 -t "$${REPO_URI}:$(IMAGE_TAG)" .
	docker push "$${REPO_URI}:$(IMAGE_TAG)"

# 3. 残りのリソースをすべて作成
apply:
	$(TF) apply $(TF_VARS)
