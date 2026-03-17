# FMIClaw（仮） 設計仕様 v0.1

## 1. 目的
Azure / M365 / File Server運用を  
AI（Codex）＋SKILLで安全に実行する基盤を構築する。

---

## 2. システム構成

```
User
 ↓
Codex CLI
 ↓
Control Layer（Intent / Policy）
 ↓
Skill（PowerShell）
 ↓
Azure / M365 / File Server
```

---

## 3. レイヤー定義

### 3.1 Control Layer

| 機能 | 内容 |
|---|---|
| Intent解析 | ユーザ要求の解釈 |
| Policy判定 | 実行可否判定 |
| Skill選択 | 実行対象の決定 |

### 3.2 Skill Layer

| 項目 | 内容 |
|---|---|
| 実装 | PowerShell (.ps1) |
| 単位 | 1操作単位 |
| 入力 | パラメータ必須 |
| 出力 | ログ |

---

## 4. シナリオ

### 4.1 開発（IT）
Skill作成 → テスト → Git登録 → 配布

### 4.2 実行（オペレーター）
サービス選択 → Codex入力 → Skill実行

制約：
- Skill作成不可
- 直接CLI禁止

---

## 5. Skill定義

### 5.1 配置

```
skills/
 ├ vm-start.ps1
 ├ vm-stop.ps1
 └ acl-update.ps1
```

### 5.2 ルール
- 副作用最小
- 破壊操作は分離
- パラメータ明示
- ログ必須

---

## 6. Control（ルール）

### 6.1 AGENTS.md

- Azure操作はskills配下のみ使用
- 直接azコマンド禁止
- 本番操作は確認必須
- 不明な操作は禁止

---

## 7. 配布

### 7.1 正本
- Git（Private）

### 7.2 配布先
\\server\ops-ai\current

### 7.3 更新フロー
Git → 管理者 → File Server

---

## 8. 実行フロー

User入力  
↓  
Codex  
↓  
Intent解析  
↓  
Policy判定  
↓  
Skill選択  
↓  
Skill実行  
↓  
結果出力  

---

## 9. 制御ルール

### 9.1 実行制御
- Skillのみ実行可
- ホワイトリスト方式

### 9.2 危険操作
対象：
- delete
- ACL変更

対策：
- 確認
- 承認

---

## 10. ログ

記録：
- user
- skill
- parameter
- result
- timestamp

---

## 11. サービスカタログ

Service → Skill

例：

| Service | Skill |
|---|---|
| VM起動 | vm-start.ps1 |
| ACL変更 | acl-update.ps1 |

---

## 12. 制約
- オペレーターは開発不可
- Skill改変不可
- カタログ外操作禁止

---

## 13. TODO（次フェーズ）
- 認証設計（Entra ID）
- 承認フロー
- ログ基盤
- 配布自動化
