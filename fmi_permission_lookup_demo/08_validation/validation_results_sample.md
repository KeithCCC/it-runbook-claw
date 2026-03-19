# Validation Results Sample

## Summary

- 実施日: 2026-03-19
- 対象: Shared Folder Effective Permission Read POC
- 判定: 条件付き合格

## Results

| ID | Result | Notes |
|---|---|---|
| VAL-01 | Pass | 直接 ACE から実効権限を取得 |
| VAL-02 | Pass | `Authenticated Users` 経由の権限を実効権限として取得 |
| VAL-03 | Pass | 実効権限なしとして返却 |
| VAL-04 | Pass | `FolderPath does not exist` を返却 |
| VAL-05 | Pass | 同一入力で同一権限要約 |
| VAL-06 | Pass | 継承断絶フォルダを記録し、配下の実効権限も取得 |

## Improvement Notes

- AD モジュールが使えない環境ではグループ解決が近似判定になる
- deny/allow の競合はフォルダ単位の集約であり、アプリケーション側の実利用判定までは行わない
