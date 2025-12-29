# セットアップガイド

## ユーザーが設定する必要のある変数一覧

以下の項目は環境に応じて設定する必要があります。

### 1. DNS/ドメイン設定（必須）

ファイル: `environments/dev/terraform.tfvars`

```hcl
# 既存のRoute53 Hosted Zone ID
route53_zone_id = "Z1234567890ABC"  # ← 設定必須

# ドメイン名
domain_name = "example.com"  # ← 設定必須

# サブドメイン（オプション）
subdomain = "app"  # デフォルト値あり
```

**設定項目:**
- `route53_zone_id`: 既存のRoute53 Hosted Zone ID
  - 確認方法: AWS Console → Route53 → Hosted Zones → Zone ID
- `domain_name`: 使用するドメイン名
- `subdomain`: アプリケーションのサブドメイン（デフォルト: "app"）

### 2. RDS設定（必須：DBパスワード、その他はオプション）

ファイル: `environments/dev/terraform.tfvars`

```hcl
# DBパスワード（必須）
db_password = "CHANGE_ME_STRONG_PASSWORD"  # 強力なパスワードに変更

# その他のRDS設定（デフォルト値あり）
db_engine_version          = "8.0"
db_instance_class          = "db.t3.micro"
db_allocated_storage       = 20
db_name                    = "wordpress"
db_username                = "admin"
db_multi_az                = false  # 本番環境ではtrueを推奨
db_backup_retention_period = 7
db_deletion_protection     = false  # 本番環境ではtrueを推奨
db_skip_final_snapshot     = true   # 本番環境ではfalseを推奨
```

**重要:** `db_password`は必ず設定してください。強力なパスワードを使用してください。

### 3. その他のオプション設定

ファイル: `environments/dev/terraform.tfvars`

```hcl
# プロジェクト名
project_name = "example"

# リージョン設定
primary_region   = "ap-northeast-1"
secondary_region = "us-west-2"

# VPC CIDR
primary_vpc_cidr   = "10.0.0.0/16"
secondary_vpc_cidr = "10.1.0.0/16"

# Route53 Routing
routing_policy = "weighted"  # または "failover"

# EC2/ASG設定
ec2_instance_type    = "t3.micro"
ec2_desired_capacity = 2

# 共通タグ
common_tags = {
  CostCenter = "Engineering"
  Owner      = "DevOps Team"
}
```

## セットアップ手順

### 1. 前提条件の準備

以下のリソースを事前に作成してください：

- [ ] Route53 Hosted Zone（ドメインの登録とHosted Zone作成）
- [ ] AWS CLIの設定（ローカル環境）
- [ ] 強力なDBパスワードの生成

### 2. 設定ファイルの作成

```bash
cd environments/dev
cp terraform.tfvars.example terraform.tfvars
```

### 3. 必須変数の設定

`terraform.tfvars`を編集して、以下の必須項目を設定してください：

**必須項目:**
- `route53_zone_id`
- `domain_name`
- `db_password`

### 4. Terraform実行

```bash
# 初期化
terraform init

# Plan確認
terraform plan

# 適用（人間が確認してから実行）
terraform apply
```

## 設定値の確認方法

### Route53 Hosted Zone IDの確認

```bash
# AWS CLI
aws route53 list-hosted-zones --query 'HostedZones[*].[Name,Id]' --output table

# または AWS Console
# Route53 → Hosted Zones → Zone IDをコピー
```

## トラブルシューティング

### ACM証明書の検証エラー

```
Error: error waiting for ACM Certificate validation
```

→ Route53 Hosted ZoneのNSレコードがドメインレジストラに正しく設定されているか確認してください。

### Provider設定エラー

```
Error: Provider configuration not present
```

→ Module内でprovider aliasが正しく指定されているか確認してください。

## リソースの削除

```bash
cd environments/dev
terraform destroy
```

注意: Route53 Hosted Zoneなど保護されたリソースは削除されません。

## よくある質問

**Q: 既存のRoute53 Hosted Zoneがない場合はどうすればいいですか？**

A: Route53でHosted Zoneを作成し、ドメインレジストラのNSレコードをHosted ZoneのNSレコードに設定してください。

**Q: リージョンを変更したい場合はどうすればいいですか？**

A: `terraform.tfvars`の`primary_region`/`secondary_region`と、対応する`availability_zones`を変更してください。

**Q: コストを最小化したい場合は？**

A:
- `db_instance_class = "db.t3.micro"`（最小インスタンス）
- `ec2_instance_type = "t3.micro"`（最小インスタンス）
- `ec2_desired_capacity = 1`（台数削減）
- VPC moduleで`single_nat_gateway = true`（NAT Gateway削減）

## 参考資料

- [Terraform AWS Provider Documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS Multi-Region Architecture](https://aws.amazon.com/solutions/implementations/multi-region-application-architecture/)
- [Route53 Health Checks](https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/dns-failover.html)
