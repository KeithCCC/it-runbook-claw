# Service Definition

## Service Name
共有フォルダアクセス権付与

## Service ID
SVC-FILE-ACCESS-001

## Purpose
業務上必要なユーザまたはグループに対して、承認済みの共有フォルダアクセス権を付与する。

## User-facing Description
社内共有フォルダへのアクセス権を付与・変更します。

## Scope
- Windows File Server 上の共有フォルダ
- NTFS 権限付与
- 必要に応じて AD セキュリティグループへの追加

## Out of Scope
- フォルダ新規作成
- フォルダ構造変更
- データ移行
- 緊急障害対応

## Inputs Required from Requester
- 対象ユーザまたはグループ
- 対象フォルダパス
- 必要権限（Read / Modify / FullControl）
- 依頼理由
- 所有部門またはデータオーナー承認

## SLA
- 標準: 2営業日以内
- 緊急: 別途承認時のみ

## Fulfilment Model
- Request Type: Service Request
- Fulfilment Playbook: `PB-FILE-ACCESS-GRANT-001`

## Risks
- 誤った対象への権限付与
- 過剰権限付与
- 証跡不足による監査不備

## Controls
- 承認必須
- Path whitelist 対象のみ自動化
- Dry-run / verify / audit log を必須化
