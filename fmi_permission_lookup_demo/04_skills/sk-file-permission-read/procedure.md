# Procedure: Shared Folder Effective Permission Read Skill

## Purpose

指定ユーザについて、指定共有フォルダとその配下に対する実効権限を読み取り専用で分析し、継承が切れている地点を記録したうえで問い合わせ回答に使える形で返す。

## Inputs

- `request_id`
- `subject_user.sam_account_name`
- `resource.path`

## Operator Guidance

- 本 Skill は読み取り専用であり ACL を変更しない
- 対象パスが存在しない場合は処理しない
- 実効権限判定は、対象ユーザ自身、汎用主体、取得できるグループ情報をもとに行う
- 継承が切れているサブフォルダは重要ポイントとして記録し、その配下も継続して探索する
- ActiveDirectory モジュールが使えない環境では、汎用主体ベースの近似判定として返す

## Steps

1. **Request 確認**
   - Request ID が記録されていること
   - 依頼理由が記録されていること

2. **Target Path 確認**
   - 共有フォルダパスまたは絶対パスが指定されていること
   - 対象パスが実在すること

3. **Identity 解決**
   - 対象ユーザを正規化する
   - `Authenticated Users`、`Users`、`Everyone` などの汎用主体を候補に加える
   - 取得可能な場合は AD グループも候補に加える

4. **Action 実行**
   - `get_ntfs_access.ps1` を実行する
   - 指定パス配下を再帰的に走査する
   - 各フォルダで適用される ACE を収集する
   - Allow/Deny から実効権限を集計する
   - 継承が切れているフォルダを記録する
   - 継承が切れていてもその配下の探索は継続する

5. **結果要約**
   - 実効権限があったフォルダ一覧を要約する
   - 継承が切れているフォルダ一覧を別枠で記録する
   - グループ解決方法と失敗理由があれば添付する

6. **Evidence 保存**
   - 実行者
   - 実行時刻
   - 対象ユーザ
   - 対象パス
   - 実効権限要約
   - グループ解決情報

## Stop Conditions

- 対象パス未存在
- 必須入力不足
- ACL 読み取り失敗

## Expected Outcome

- 適用された ACE と実効権限が JSON で返る
- 継承が切れているサブフォルダ一覧が JSON で返る
- チケットまたはログに結果要約が残る
