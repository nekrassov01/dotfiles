# PR #<number> レビュー

- 対象: <url>
- ブランチ: `<head>` → `<base>`
- 対象 SHA: base `<base-sha>` / head `<head-sha>`
- 差分: `git diff <base-sha>...<head-sha>`
- 方法: 静的確認のみ。テストと型チェックはローカルで実行していない
- 報告範囲: クリティカルな指摘のみ

## 結論

- 判定: <クリティカルな指摘はなし | N 件>

## 指摘

<!-- 指摘が無いときはこの節ごと削除する -->

### 1. <one-line defect>

- 問題: <what breaks, with file:line>
- 理由: <evidence from code or consumers>
- 修正案: <concrete fix>

## 確認した観点

| 観点 | 結果 | 根拠 |
| --- | --- | --- |
| <risk that was checked> | 問題なし | <file:line, consumer, legacy comparison> |

## 備考

- <known risks, dependencies on related PRs and merge or deploy order, out-of-scope defects found in other repositories>
