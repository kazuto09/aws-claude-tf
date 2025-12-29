# Dev Environment

## セットアップ手順

### 1. 前提条件の確認

以下が事前に作成されていることを確認してください：

- Route53 Hosted Zone（既存のドメイン）
- AWS CLIの設定（ローカル環境）

### 2. 変数ファイルの作成

```bash
cd environments/dev
cp terraform.tfvars.example terraform.tfvars
```

`terraform.tfvars` を編集して、以下の値を設定してください：

**必須項目:**
- `route53_zone_id`: 既存のRoute53 Hosted Zone ID
- `domain_name`: 実際のドメイン名
- `db_password`: RDS用の強力なパスワード

詳細は [SETUP_GUIDE.md](/SETUP_GUIDE.md) を参照してください。

### 3. Terraformの初期化

```bash
terraform init
```

### 4. Planの確認

```bash
terraform plan
```

### 5. インフラのデプロイ

**重要:** 必ずPlanの内容を確認してから実行してください。

```bash
terraform apply
```

## 注意事項

- このコードは学習用途のため、本番環境ではセキュリティ要件等を追加で検討してください
- `enable_deletion_protection` は本番環境では `true` に設定することを推奨します
- コスト最適化のため、不要になったリソースは削除してください

## デプロイ後の確認

```bash
# Outputsの確認
terraform output

# Primary ALB DNS名の確認
terraform output primary_alb_dns_name

# アプリケーションドメインの確認
terraform output application_domain
```

## リソースの削除

```bash
terraform destroy
```

注意: Route53 Hosted Zoneなど保護されたリソースは削除されません。
