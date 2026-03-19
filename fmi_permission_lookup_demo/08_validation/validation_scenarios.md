# Validation Scenarios

## Goal

代表ケースで実効権限分析の精度と再現性を確認する。

## Scenarios

| ID | Input | Expected |
|---|---|---|
| VAL-01 | 直接 ACE があるユーザを指定 | 実効権限が `EffectiveAccess` に返る |
| VAL-02 | `Authenticated Users` 経由で権限があるユーザを指定 | 汎用主体経由の権限が実効権限として返る |
| VAL-03 | 存在しないユーザを指定 | `NoEffectiveAccess` で返る |
| VAL-04 | 存在しないパスを指定 | エラーとして返る |
| VAL-05 | 同一入力を再実行 | 同等の実効権限結果を返す |
| VAL-06 | 配下に継承断絶フォルダがある | 断絶フォルダを記録しつつ、その配下も探索結果に含める |
