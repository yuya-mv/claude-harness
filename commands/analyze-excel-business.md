---
description: フォルダ内の全Excelファイルを読み取り専用で解析し、Mermaid図付きの業務分析レポート（.md）を作成する
argument-hint: [対象フォルダパス（省略時は現在のフォルダ）]
allowed-tools: Bash(python*), Bash(pip*), Read, Write, Glob
---

# Excel業務分析レポート作成

## タスク概要
引数で指定されたフォルダ（省略時は現在の作業ディレクトリ）にある全Excelファイル（.xlsx / .xls / .xlsm / .xlsb / .csv）を**読み取り専用**で解析し、業務分析レポートを `業務分析レポート.md` として作成する。

**重要**: ファイルの内容は一切編集・変更しないこと。

## 実行フロー

### STEP 1: 環境確認とファイル探索

1. 対象フォルダを決定する
   - 引数がある場合: 引数のパスを使用
   - 引数がない場合: 現在の作業ディレクトリを使用

2. openpyxlがインストールされていることを確認する。なければインストール：
   ```
   pip install openpyxl --quiet
   ```

3. 対象フォルダ内の全Excelファイルを探索し、一覧を表示する（ファイル名・サイズ・更新日）

### STEP 2: Excelファイルの読み込み

各Excelファイルを以下のPythonスクリプトパターンで**読み取り専用**で開き、全シートの内容を取得する：

```python
import openpyxl, sys, os
sys.stdout.reconfigure(encoding='utf-8')

wb = openpyxl.load_workbook(filepath, read_only=True, data_only=True)
for sheet_name in wb.sheetnames:
    ws = wb[sheet_name]
    for row in ws.iter_rows():
        vals = [str(c.value) if c.value is not None else '' for c in row]
        non_empty = [v for v in vals if v.strip()]
        if non_empty:
            print(' | '.join(non_empty))
wb.close()
```

取得した内容から以下を把握する：
- 業務プロセス名と一覧
- 関係者・担当者
- INPUT / DO / OUTPUT（業務定義の場合）
- 処理ステップとフロー
- トリガー・所要時間・発生頻度
- コメント・備考・疑問点

### STEP 3: 業務分析

収集したデータを分析し、以下を整理する：

1. **事業・業務概要**: 何のシステム/業務か、取扱サービス・商品
2. **登場人物・組織**: 社内・社外の関係者一覧と役割
3. **業務プロセス一覧**: カテゴリ別に分類、件数・概要を整理
4. **標準的なフロー**: 繰り返しパターンを抽出
5. **主要成果物**: 生成されるファイル・データ・ツール
6. **課題・リスク**: コメントや未定義箇所から検出
7. **システム化の示唆**: 自動化・効率化の候補

### STEP 4: レポート作成

以下の構成で `業務分析レポート.md` を作成する（Mermaid図を必ず含める）：

```
# [プロジェクト名] 業務分析レポート

## 1. 分析対象ファイル一覧（表）
## 2. 事業・業務概要
   - mindmapまたはgraph図でサービス・取扱領域を表現
## 3. 登場人物・組織
   - graph TDで組織関係図
   - 役割一覧表
## 4. 全体業務フロー図
   - flowchartで全体の処理フロー
   - 業務カテゴリ分類図
## 5. 詳細フロー図（主要業務ごと）
   - sequenceDiagram または flowchart
## 6. 業務プロセス一覧（表）
   - No.・業務名・主担当・所要時間・トリガー・INPUT・OUTPUT
## 7. 主要成果物・システム一覧（表）
## 8. 情報フロー（情報の地図がある場合）
## 9. 課題・特記事項
   - ファイルコメントからの検出事項
   - 運用リスク・例外処理
   - 未定義・未完了の業務
## 10. 部門別業務負荷（pie図またはgantt図）
## 11. システム化の考察
    - 自動化候補（graph TD）
    - 必要マスタデータ
    - 権限設計
## 12. まとめ
    - 全体像図
    - 課題サマリー表
    - 期待される機能一覧
```

### STEP 5: 完了確認

- 作成したファイルのパスを表示する
- ファイル内の元Excelファイルは一切編集していないことを確認する

## 注意事項

- `openpyxl.load_workbook()` は必ず `read_only=True, data_only=True` を指定する
- 文字コードは `sys.stdout.reconfigure(encoding='utf-8')` を使用する
- 出力ファイルは対象フォルダ内（または引数指定パス内）に `業務分析レポート.md` として保存する
- 既存の `業務分析レポート.md` がある場合は上書きしてよい
- Mermaid図は少なくとも以下を含めること:
  - 全体業務フロー図（flowchart）
  - 組織関係図（graph TD）
  - 主要業務の詳細フロー（sequenceDiagram または flowchart）
  - 業務負荷の可視化（pie または gantt）
