# Skill Sample Usage

## 対象コマンド

```powershell
& "C:\CC.Playground\projects\it-runbook-claw\fmi_permission_lookup_demo\04_skills\sk-file-permission-read\actions\get_ntfs_access.ps1" `
  -RequestId "TEST-001" `
  -SamAccountName "FRONTIER-MGMT\kchen" `
  -FolderPath "C:\CC.Playground\projects\it-runbook-claw\fmi_permission_lookup_demo\07_agent_module\test"
```

このコマンドは、`FRONTIER-MGMT\kchen` というユーザについて、`test` フォルダとその配下に対する実効権限を解析した結果を JSON で返している。

## 出力全体の要点

- 実行自体は成功している
- 対象は `test` と `test\test-level2` の 2 フォルダ
- `kchen` に直接 ACL がなくても、`Authenticated Users` や `BUILTIN\Users` 経由で実効権限ありと判定されている
- 継承が切れているサブフォルダは見つかっていない

## フィールドごとの説明

### RequestId

- 値: `TEST-001`
- この実行を識別するための ID
- チケット番号やログ識別子として使う想定

### SamAccountName

- 値: `FRONTIER-MGMT\kchen`
- 調査対象のユーザ
- ドメイン付きで指定している

### FolderPath

- 値: `C:\CC.Playground\projects\it-runbook-claw\fmi_permission_lookup_demo\07_agent_module\test`
- 調査対象の起点フォルダ
- この配下を再帰的に調べる

### ResolvedPrincipals

- 実効権限判定に使った主体一覧
- ここには次が含まれる
  - 入力そのもの: `FRONTIER-MGMT\kchen`
  - samAccountName 単体: `kchen`
  - 汎用主体: `Authenticated Users`, `BUILTIN\Users`, `Everyone`, `INTERACTIVE`
  - ドメイン既定グループ候補: `FRONTIER-MGMT\Domain Users`, `FRONTIER-MGMT\Users`
  - AD から取得できたグループ一覧

`Reason` の意味:
- `input_exact`: 入力値そのもの
- `sam_account_name`: ユーザ名だけを取り出した候補
- `generic_principal`: 多くのユーザに適用されうる Windows の汎用主体
- `domain_default_group`: ドメイン指定から推定した既定グループ
- `group_membership`: AD から取得した所属グループ

### GroupResolution

- `Method: active_directory`
  - グループ取得に Active Directory モジュールを使ったことを示す
- `Errors`
  - `FRONTIER-MGMT\kchen` という表記では AD オブジェクトが見つからなかった
  - ただしその後 `kchen` など他の候補で解決できたため、全体としては処理継続している

このため、エラーが 1 件出ていても実行失敗ではない。

### InspectedFolderCount

- 値: `2`
- 調べたフォルダ数
- 今回は以下の 2 つ
  - `test`
  - `test\test-level2`

### EffectiveAccess

- 実効権限があると判定されたフォルダ一覧
- 今回は 2 フォルダとも実効権限あり

各要素の意味:

- `Path`
  - 対象フォルダ

- `InheritanceBroken`
  - そのフォルダで継承が切れているか
  - 今回は両方 `false`

- `ApplicableCount`
  - 実効権限判定に使われた ACE の件数
  - 今回は各フォルダ 3 件

- `ApplicableEntries`
  - 実際に適用対象とみなした ACE 一覧
  - 今回は次の 3 件
    - `BUILTIN\Users` の `ReadAndExecute`
    - `NT AUTHORITY\Authenticated Users` の `Modify`
    - `NT AUTHORITY\Authenticated Users` の継承用 ACE

- `AllowRights`
  - Allow ACE を合算した結果

- `DenyRights`
  - Deny ACE を合算した結果
  - 今回は `None`

- `EffectiveRights`
  - `Allow - Deny` の結果
  - 今回は `Mask:-535625281`

- `HasEffectiveAccess`
  - 実効権限ありかどうか
  - 今回は `true`

### Mask:-535625281 の意味

この値は Windows の ACL ビットマスクの合算結果で、標準名へ安全に戻せない特殊ビットを含んでいるため、そのままマスク値で表示している。

今回の `ApplicableEntries` を見る限り、少なくとも以下は含まれていると読める。

- `BUILTIN\Users` による `ReadAndExecute`
- `Authenticated Users` による `Modify`

つまり、`kchen` はこのフォルダに対して実質的にアクセス可能と判断してよい。

### InheritanceBreaks

- 値: 空配列
- 継承が切れているフォルダは見つからなかった
- すべて親からの継承で権限が入っている状態

### ResultSummary

```text
Found effective access on 2 folder(s) and detected 0 inheritance break point(s) under C:\CC.Playground\projects\it-runbook-claw\fmi_permission_lookup_demo\07_agent_module\test
```

意味:
- 2 フォルダで実効権限あり
- 継承断絶ポイントは 0 件

### ExecutedAt

- 実行時刻
- ログや監査用

### Status

- 値: `Success`
- 実効権限が見つかったので成功

## この結果から分かること

1. `FRONTIER-MGMT\kchen` というユーザは、`test` と `test\test-level2` に対して実効権限を持っている
2. その権限は、ユーザ直接付与ではなく `Authenticated Users` や `BUILTIN\Users` などの主体経由で成立している
3. 継承は切れていないため、フォルダ構造内で特別な ACL 分岐は起きていない
4. 今回の結果は「直接 ACL に名前があるか」ではなく、「アクセス主体として適用される ACE があるか」を見ている

## 補足

- `Get-Acl` の標準表示で見える `Owner` は、この Skill の権限判定には使っていない
- この Skill は Windows の完全なアクセス判定エンジンそのものではないが、運用上の実効権限確認には使える形になっている
