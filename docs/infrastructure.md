# Infrastructure

## 構成図

```mermaid
flowchart LR
    User((User)) -->|HTTP| ALB

    subgraph VPC
        subgraph Public Subnet
            ALB[ALB]
            ECS[ECS Fargate]
        end
        subgraph Private Subnet
            RDS[(RDS PostgreSQL<br/>+ pgvector)]
        end
    end

    ALB --> ECS
    ECS --> RDS
    ECS -->|Gateway Endpoint| S3[(S3)]
    ECS --> Bedrock[Bedrock]
    SM[Secrets Manager] -.-> ECS
    ECR[ECR] -.-> ECS
    ECS -.-> CWL[CloudWatch Logs]
```

## 利用する AWS サービス

| サービス | 用途 |
|---|---|
| VPC | ネットワーク。Public Subnet に ALB / ECS、Private Subnet に RDS を配置 |
| ALB | API のエンドポイント。ECS へリクエストを振り分ける |
| ECS (Fargate) | Spring Boot アプリの実行 |
| ECR | コンテナイメージの保管 |
| RDS for PostgreSQL | アプリデータと、学習ノートの埋め込みベクトル（pgvector）の保存 |
| S3 | 学習ノートの保管 |
| Bedrock | 埋め込み生成（Titan Text Embeddings V2）とクイズ生成（Claude） |
| Secrets Manager | DB 認証情報の管理 |
| CloudWatch Logs | アプリログの保存 |
| IAM | ECS タスク実行ロール / タスクロール |
| AWS Budgets | 月額コストの超過通知 |

### 主なリソース設定

| リソース | 設定 |
|---|---|
| VPC | `10.0.0.0/16` |
| Public Subnet | `10.0.0.0/24`（1a）、`10.0.1.0/24`（1c） |
| Private Subnet | `10.0.10.0/24`（1a）、`10.0.11.0/24`（1c） |
| ECS タスク | Fargate / ARM64 / 0.25 vCPU / 1 GB / desired count 1 |
| RDS | PostgreSQL 17 / `db.t4g.micro` / Single-AZ / gp3 20 GB |
| CloudWatch Logs | 保持期間 7 日 |

### Security Group

| SG | Inbound |
|---|---|
| `alb-sg` | 80/tcp from 許可した IP（`allowed_cidr_blocks`） |
| `ecs-sg` | 8080/tcp from `alb-sg` |
| `rds-sg` | 5432/tcp from `ecs-sg` |

## リソース作成・設計時の注意点

### ネットワーク

- NAT Gateway は使わない（月 $45 程度の固定費がかかるため）。ECS タスクは Public Subnet に置いて Public IP を付与し、受信は `ecs-sg` で ALB からのみに制限する
- RDS は Single-AZ だが、DB サブネットグループの要件により Private Subnet は 2 AZ 分作成する
- S3 へのアクセスは Gateway VPC Endpoint 経由にする（無料）

### アクセス制御

- 現時点では認証も HTTPS もないため、ALB の受信元は自分の IP のみに限定する。全公開すると第三者から API を呼ばれ、Bedrock の利用料が発生する。アプリの動作確認後に、HTTPS 化（独自ドメイン + ACM）と Cognito による認証の導入を検討する
- IAM はリソース ARN を絞って最小権限にする
  - タスク実行ロール: ECR pull、CloudWatch Logs 書き込み、DB シークレット取得
  - タスクロール: 学習ノートバケットの `s3:GetObject` / `s3:ListBucket`、使用モデルに限定した `bedrock:InvokeModel`
- AWS へのアクセスはタスクロールの一時認証情報を使い、アクセスキーは発行しない

### データ・シークレット

- RDS のマスターパスワードは `manage_master_user_password = true` で Secrets Manager に管理させる（tfstate にパスワードが残らない）
- DB 認証情報はタスク定義の `secrets` で環境変数として渡す。`application.properties` の値は ECS の環境変数で上書きされる
- RDS はストレージ暗号化を有効にし、`rds.force_ssl = 1` で SSL 接続を強制する
- pgvector の有効化（`CREATE EXTENSION vector`）とテーブル作成はアプリ側で行う
- S3 バケットは Block Public Access を全て有効、SSE-S3、バージョニング有効にする

### コンテナ

- ECR はタグを IMMUTABLE にし、push 時のイメージスキャンを有効にする
- コンテナは非 root ユーザで実行する（Dockerfile に `USER` を追加）
- ALB のヘルスチェックに Actuator を使うため、`spring-boot-starter-actuator` を追加する
- Fargate を ARM64 で動かすため、イメージは `linux/arm64` でビルドする

### Bedrock

- Terraform で作成するリソースはなく、IAM の権限付与のみ
- Claude は東京リージョンで利用可能なモデル / 推論プロファイルを確認して指定する
- モデルアクセスの有効化が必要な場合はコンソールで事前に行う

### リポジトリ（Public）に含めない値

- AWS アカウント ID、ARN、ALB の DNS 名、RDS エンドポイント、許可する IP、通知先メールアドレス
- これらは `terraform.tfvars` に記載し、Git 管理対象外にする（`terraform.tfvars.example` のみコミット）
- `*.tfstate`、`.terraform/` もコミットしない。`.terraform.lock.hcl` はコミットする

### コスト

- 常時稼働で月 $47 程度（ALB ~$20、RDS ~$15、Fargate ~$10、その他 ~$2）
- 使わない期間は ECS の desired count を 0、RDS を停止する（RDS は停止後 7 日で自動起動するので注意）
- AWS Budgets で月額予算のアラートを設定する

## Terraform

### ディレクトリ構成

```
infra/
├── bootstrap/                      # tfstate 用 S3 バケット（ローカル state で初回のみ apply）
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── versions.tf
├── envs/
│   └── dev/
│       ├── main.tf                 # モジュール呼び出し
│       ├── locals.tf               # 命名プレフィックス、ロググループ名など
│       ├── backend.tf              # S3 backend（use_lockfile = true）
│       ├── providers.tf            # AWS provider、default_tags
│       ├── versions.tf             # Terraform / provider のバージョン制約
│       ├── variables.tf
│       ├── outputs.tf
│       ├── terraform.tfvars.example
│       └── .terraform.lock.hcl
└── modules/
    ├── network/
    │   ├── vpc.tf                  # VPC, Internet Gateway
    │   ├── subnets.tf              # Public / Private Subnet
    │   ├── routes.tf               # Route Table, Association
    │   ├── security_groups.tf      # alb-sg, ecs-sg, rds-sg
    │   ├── endpoints.tf            # S3 Gateway Endpoint
    │   ├── variables.tf
    │   └── outputs.tf
    ├── storage/
    │   ├── s3.tf                   # 学習ノート用バケット
    │   ├── variables.tf
    │   └── outputs.tf
    ├── database/
    │   ├── rds.tf                  # DB インスタンス, DB Subnet Group
    │   ├── parameter_group.tf      # rds.force_ssl
    │   ├── variables.tf
    │   └── outputs.tf
    ├── ecr/
    │   ├── ecr.tf                  # リポジトリ, ライフサイクルポリシー
    │   ├── variables.tf
    │   └── outputs.tf
    ├── iam/
    │   ├── ecs_task_execution_role.tf
    │   ├── ecs_task_role.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── ecs/
    │   ├── cluster.tf
    │   ├── task_definition.tf
    │   ├── service.tf
    │   ├── alb.tf                  # ALB, Target Group, Listener
    │   ├── logs.tf                 # CloudWatch Log Group
    │   ├── variables.tf
    │   └── outputs.tf
    └── budget/
        ├── budget.tf
        ├── variables.tf
        └── outputs.tf
```

### 適用順

1. `bootstrap`
2. `envs/dev`（`network` → `storage` / `database` / `ecr` → `iam` → `ecs` → `budget`）
   - `ecs` の apply 前に ECR へイメージを push しておく
