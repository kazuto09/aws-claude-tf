# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## プロジェクト概要

このリポジトリは、TerraformでAWS上にマルチリージョン冗長構成を構築するための学習用プロジェクトです。

- **冗長化方式**: Active-Active（2リージョン）
- **Primary Region**: `ap-northeast-1`
- **Secondary Region**: `us-west-2`
- **構成要素**: VPC (Public/Private Subnet + NAT Gateway)、ALB、Route53、ACM、RDS (MySQL)、EC2/ASG (WordPress)

## 重要な制約事項

### コマンド実行ポリシー

**すべてのTerraform/AWSコマンドは人間が手動で実行する**

以下のコマンドは実行提案のみ可能で、自動実行は禁止：
- `terraform apply`
- `terraform destroy`
- `terraform import`
- AWS CLIコマンド全般

コードの生成・修正・説明のみを担当すること。

### 保護対象リソース

以下のリソースは削除・再作成・上書き禁止：
- Route53 Hosted Zone（既存のものを利用）
- 既存のIAM User/Role/Policy
- 明示的に「既存」と定義されたすべてのリソース

Terraform管理下に置く場合は `lifecycle { prevent_destroy = true }` を必須とする。

### 推測で決めてはいけない項目

以下は不明時にTODOとして明示すること：
- CIDR範囲の変更
- 冗長化方式の変更
- リージョンの追加
- DB/ストレージ構成の追加
- セキュリティポリシーの厳格化

## アーキテクチャ設計

### ネットワーク設計
- **VPC CIDR**: リージョン間で重複させない
  - ap-northeast-1: `10.0.0.0/16`
  - us-west-2: `10.1.0.0/16`
- **Subnet**: Public SubnetとPrivate Subnetを各AZに作成
  - Public Subnet: ALB配置用
  - Private Subnet: EC2 (WordPress)、RDS配置用
- **NAT Gateway**: Private SubnetからのインターネットアクセスH用（cost optimization可能：single_nat_gateway）

### ロードバランシング
- 各リージョンにALBを作成（internet-facing）
- HTTPS対応必須
- Route53でHealth Checkとトラフィック分散

### 証明書
- ACM使用（各リージョンで発行）
- DNS検証利用
- Route53レコードはTerraformで管理

### アプリケーション
- **WordPress**: EC2 + Auto Scaling Groupで冗長化
- **データベース**: RDS MySQL（各リージョン独立）
- **デプロイ**: User Dataスクリプトで自動インストール

## Terraform構成方針

### Provider設定
- **必須**: provider aliasを使用して複数リージョンに対応
- default providerに依存しないこと

### Module化
**可能な限りmodule化を行う**

以下は必ずmodule化する：
- VPC (Public/Private Subnet, NAT Gateway含む)
- ALB
- ACM
- Route53（レコード、Health Check）
- Security Group
- RDS (MySQL)
- EC2/ASG (WordPress)

その他のリソースも再利用性・保守性を考慮してmodule化を検討する。

### Backend
- ローカルbackend（terraform.tfstateはローカルに保存）
- S3/DynamoDB backendは使用しない（学習用途のため）

## 命名規則

リソース名形式: `<project>-<env>-<region>-<resource>`

例:
- `example-dev-apne1-alb`

環境名: `dev`

## 開発フロー

1. Terraformコードの作成・修正
2. 変更内容の説明とコマンド実行例の提示
3. 人間が内容を確認後、手動でコマンド実行

## 成果物の要件

Terraform applyにより以下が再現可能であること：
- 2リージョンにVPC (Public/Private Subnet + NAT Gateway) が存在
- 2リージョンにALB、RDS、EC2/ASGが存在
- Route53によるトラフィック分散
- 片系リージョン停止時もサービス継続可能
- WordPressが各リージョンで動作し、ALB経由でアクセス可能
