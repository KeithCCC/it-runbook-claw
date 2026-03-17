# Procedure: TargetFolder Access Grant Skill

## Purpose
承認済みの共有フォルダアクセス権付与リクエストを、安全に実行する。

## Inputs
- `request_id`
- `subject_user.sam_account_name`
- `resource.path`
- `requested_access.ntfs_right`
- `approval.approved_at`

## Operator Guidance
- 承認が確認できない依頼は処理しない
- 権限は原則 `Read` または `Modify` とし、`FullControl` は別承認を要する
- 共有フォルダパスはホワイトリスト配下のみ許可

## Steps
1. **Request確認**
   - Request ID がチケットに存在すること
   - 承認者、承認時刻、依頼理由が記録されていること

2. **Subject User確認**
   - `samAccountName = UserA` が AD 上に存在すること
   - 無効化済み、削除予定アカウントでないこと

3. **Target Path確認**
   - `\\filesrv01\DeptShare\TargetFolder` が存在すること
   - 自動化対象の共有フォルダ配下であること

4. **Right妥当性確認**
   - 指定権限が `Read / Modify / FullControl` のいずれかであること
   - 本シナリオでは `Modify`

5. **Dry-run実施**
   - 実行予定コマンドと影響対象を表示
   - Operator が内容を確認

6. **Action実行**
   - `grant_ntfs_access.ps1` を実行

7. **Verification実行**
   - `verify_ntfs_access.ps1` を実行
   - ACL に `UserA` のエントリが存在すること

8. **Evidence保存**
   - 実行者
   - 実行時刻
   - 実行コマンド要約
   - 結果

## Stop Conditions
- 承認なし
- 対象ユーザ未存在
- 対象パス不正
- FullControl 指定なのに追加承認なし

## Rollback
- 誤付与時は ACL エントリを削除する rollback skill を使用

## Expected Outcome
- `UserA` に `TargetFolder` への `Modify` 権限が付与されている
- チケットに証跡が残っている
