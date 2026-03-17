# FMI Skill Demo: フォルダ `TargetFolder` へのアクセス権付与

このサンプルは、以下のシナリオを **Service / Service Request / Playbook / Skill / Procedure / Action** に分解して、運用で使える形に落とした一式です。

## シナリオ
- 対象ユーザ: `UserA`
- 対象フォルダ: `\\filesrv01\DeptShare\TargetFolder`
- 要求内容: `Modify` 権限付与
- 依頼理由: 業務上必要なため

## ディレクトリ構成
- `01_service_catalog/` サービスカタログ定義
- `02_requests/` 個別リクエスト例
- `03_playbooks/` Fulfilment全体の流れ
- `04_skills/` Skill本体
- `05_evidence/` 監査・証跡サンプル
- `06_diagrams/` 構造図

## このサンプルでの位置づけ
- **Service**: 共有フォルダアクセス権付与
- **Service Request**: UserA に TargetFolder の権限を付与してほしい、という申請
- **Playbook**: 受付から確認、記録までの全体フロー
- **Skill**: `TargetFolder Access Grant Skill`
- **Procedure**: 入力確認、事前チェック、実行条件、検証、記録
- **Action**: PowerShell スクリプトによる ACL 変更と確認

## 注意
- 本サンプルはリアル寄りですが、実環境投入前に OU、グループ名、パス、承認経路、ログ出力先を組織実態に合わせて調整してください。
