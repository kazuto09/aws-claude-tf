# Multi-Region Redundant Infrastructure (AWS / Terraform)

## 1. Purpose（目的）

本リポジトリは、Terraform を用いて  
**AWS 上にリージョン横断で冗長化された標準的なインフラ構成**を構築することを目的とする。

本構成は以下を重視する：

- 実務で一般的に採用される構成であること
- 学習用途として理解しやすいこと
- 「すべてを盛る」のではなく、判断理由が説明できること

---

## 2. Scope（今回のスコープ）

### 含めるもの
- リージョン横断の冗長構成（2リージョン）
- Route53 を用いたトラフィック制御
- ALB を利用した HTTP / HTTPS 配信
- Terraform による IaC

### 含めないもの（今回はやらない）
- DB のグローバルレプリケーション（Aurora Global Database 等）
- Kubernetes（EKS）
- 複雑なセキュリティ要件（WAF 高度設定、Zero Trust 等）
- 本番運用を前提としたコスト最適化

---

## 3. Architecture Overview（全体構成）

### 冗長化方針
- 構成方式: **Active-Active**
- トラフィック制御:
  - Route53 の Health Check を利用
  - 両リージョンにトラフィックを振り分ける

### 利用リージョン
- Primary: `ap-northeast-1`
- Secondary: `us-west-2`

※ リージョンは Terraform の provider alias で明示的に分離すること。

---

## 4. Networking（ネットワーク設計）

### VPC
- 各リージョンに 1 VPC
- リージョン間で CIDR は重複させない

例：
- ap-northeast-1: `10.0.0.0/16`
- us-west-2: `10.1.0.0/16`

### Subnet
- Public Subnet と Private Subnet を各 AZ に作成
- Public Subnet: ALB 配置用
- Private Subnet: アプリケーション、DB 配置用
- NAT Gateway: Private Subnet からのインターネットアクセス用

---

## 5. Load Balancing / Routing

### ALB
- 各リージョンに ALB を作成
- インターネット向け (internet-facing)
- HTTPS 対応

### DNS (Route53)
- Hosted Zone は既存のものを利用する
- Terraform で以下を管理する：
  - A / AAAA レコード
  - Health Check
  - Routing Policy

---

## 6. TLS / Certificate

- ACM を使用する
- ALB 用の証明書は **各リージョンで発行**
- DNS 検証を利用する
- Route53 レコードは Terraform で管理する

---

## 7. Terraform Policy（重要）

### Terraform Backend
- S3 + DynamoDB を利用する
- Backend 用リソースは **本リポジトリでは作成しない**
- 事前に作成済みである前提とする

### Provider
- 複数リージョン対応のため、provider alias を必ず使用する
- default provider に依存しないこと

### Module
- 可能な限り module 化を行う
- 以下をmodule化：
  - VPC (Public/Private Subnet, NAT Gateway含む)
  - ALB
  - ACM
  - Route53
  - Security Group
- module は「汎用化しすぎない」ことを優先する

---

## 8. Naming Convention

- 環境名: `dev`
- リソース名は以下の形式とする：


例：
- `example-dev-apne1-alb`

---

## 9. Constraints / Do Not Decide Automatically（AIへの指示）

以下の項目については **推測で決めないこと**。  
不明な場合は README に TODO として明示すること。

- CIDR の変更
- 冗長化方式の変更
- リージョン追加
- DB / ストレージ構成の追加
- セキュリティポリシーの厳格化

---

## 10. Output Expectations（成果物）

Terraform apply により、以下が再現可能であること：

- 2リージョンに ALB が存在する
- Route53 によりトラフィックが分散される
- 片系リージョン停止時もサービス継続可能

---

## 11. Notes（補足）

- 本構成は学習目的であり、本番利用時は別途設計が必要
- コストを最小化するため、必要最小限の構成とする

---

## 12. TODO

- [ ] Terraform variables 整理
- [ ] module 構成の見直し
- [ ] README 図解追加
# Execution Policy（重要）

## Command Execution Rule

Terraform / AWS CLI / その他インフラ操作コマンドの実行は
**すべて人間が判断し、手動で実行する**。

### ローカル開発時

AI（Claude Code）は以下のみを担当する：

- Terraform コードの生成・修正
- 設計意図の言語化
- 変更内容の説明

以下は禁止する：

- `terraform apply`
- `terraform destroy`
- `terraform import`
- AWS CLI コマンドの実行提案を超えた自動実行

※ 実行コマンドが必要な場合は
AIは「実行例」を提示するに留めること。

---

# Protected Resources（削除・変更禁止）

以下のリソースは **削除・再作成・上書きを禁止**する。

Terraform に含める場合は、必ず以下を満たすこと：
- `lifecycle { prevent_destroy = true }` を設定
- 既存リソースは `import` 前提とする
- 不明点があれば TODO として明示する

## DNS / Domain
- Route53 Hosted Zone
- ルートドメインの NS / SOA レコード
- 他プロジェクトで利用中の既存レコード

## Terraform Backend
- terraform.tfstateはローカルに保存
- S3/DynamoDB backendは使用しない（学習用途のため）
- `.gitignore`で除外済み（コミット禁止）

## IAM
- 既存の IAM User / Role / Policy
- 組織共通で利用されている Role

## Network (Shared)
- 既存の VPC
- VPC Peering
- Direct Connect / VPN

## Others
- 明示的に「既存」と定義されたリソースすべて

