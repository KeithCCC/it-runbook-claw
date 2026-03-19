# FMI Permission Lookup POC

このサンプルは、共有フォルダ権限情報取得を対象にした POC 一式です。手動登録、Skill 自動化、Agent オーケストレーション、検証、限定本番運用までの成果物を 1 つの構成で管理します。権限取得 Skill は指定フォルダ配下を再帰走査し、継承が切れているサブフォルダを記録しつつ探索を継続します。

## Scenario

- 対象ユーザ: `UserA`
- 対象フォルダ: `\\filesrv01\DeptShare\TargetFolder`
- 要求内容: 対象ユーザの権限情報取得
- 実行モード: 手動登録 -> Skill 実行 -> Agent 経由呼び出し

## Directory Layout

- `00_phase1_manual/`: Runbook DB と SharePoint リストの手動登録資料
- `01_service_catalog/`: サービス定義
- `02_requests/`: サンプル依頼
- `03_playbooks/`: POC 実行フロー
- `04_skills/`: 権限情報取得 Skill
- `05_evidence/`: 監査・実行ログのサンプル
- `06_diagrams/`: 構造図
- `07_agent_module/`: 自然言語入力を Skill 実行指示へ変換するモジュール
- `08_validation/`: 検証シナリオと結果サンプル
- `09_pilot_operations/`: 限定本番運用資料

## POC Mapping

- Phase 1: `00_phase1_manual/`
- Phase 2: `04_skills/`
- Phase 3: `07_agent_module/`
- Phase 4: `08_validation/`
- Phase 5: `09_pilot_operations/`

## Notes

- 本サンプルは読み取り専用の権限確認を扱います
- 実環境投入前にファイルサーバー、SharePoint リスト名、DB スキーマ、ログ保管先を組織実態に合わせて調整してください
