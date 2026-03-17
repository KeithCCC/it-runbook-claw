# Rollback Plan

## Scenario
誤ったユーザに ACL を付与した、または誤った権限を付与した場合。

## Rollback Conditions
- チケット内容と実行結果の不一致
- 承認対象外の権限付与
- フォルダオーナーからの差し戻し

## Rollback Action
1. `Get-Acl` で対象 ACL を確認
2. `FileSystemAccessRule` を対象ユーザで特定
3. `RemoveAccessRule` を実施
4. 再度 `Get-Acl` で検証
5. チケットに理由と実施内容を記録

## Required Evidence
- 誤付与の根拠
- 削除前 ACL
- 削除後 ACL
- 実施者 / 実施時刻
