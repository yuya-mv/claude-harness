# Claude Code Harness

Claude Code の開発体験を別PCでも再現するためのポータブルハーネス。

## 含まれるもの

### Scripts (Hooks)
- **session-start.js** - セッション開始時に前回のコンテキストを自動ロード
- **session-end.js** - セッション終了時にサマリーを自動保存（トランスクリプト解析）

### Scripts (Library)
- **utils.js** - クロスプラットフォームユーティリティ（Windows/macOS/Linux対応）
- **session-manager.js** - セッション CRUD 操作
- **session-aliases.js** - セッションエイリアス管理

### Commands
- **sessions** - セッション履歴管理（一覧・ロード・エイリアス）
- **save-session** - セッション状態の手動保存
- **resume-session** - 前回セッションの再開
- **analyze-excel-business** - Excel 業務分析レポート生成
- **guild** - 仮想ギルド組織管理

### Settings Template
- 汎用パーミッション（git, npm, node 等）
- セキュリティ deny ルール（.ssh, .env, .aws）
- SessionStart / Stop フックの設定

## セットアップ

### 前提条件
- **Node.js** v18+ (フックの実行に必要)
- **Claude Code** CLI がインストール済み

### Unix / macOS / Git Bash (Windows)

```bash
git clone https://github.com/yuya-mv/claude-harness.git
cd claude-harness
chmod +x setup.sh
./setup.sh
```

ドライラン（変更を確認するだけ）:
```bash
./setup.sh --dry-run
```

既存の settings.json を上書き:
```bash
./setup.sh --force
```

### Windows (PowerShell)

```powershell
git clone https://github.com/yuya-mv/claude-harness.git
cd claude-harness
.\setup.ps1
```

ドライラン:
```powershell
.\setup.ps1 -DryRun
```

## インストール後の構造

```
~/.claude/
├── settings.json              # グローバル設定（テンプレートから生成）
├── scripts/
│   ├── hooks/
│   │   ├── session-start.js   # SessionStart フック
│   │   └── session-end.js     # Stop フック
│   └── lib/
│       ├── utils.js           # 共通ユーティリティ
│       ├── session-manager.js # セッション管理
│       └── session-aliases.js # エイリアス管理
├── commands/
│   ├── sessions.md
│   ├── save-session.md
│   ├── resume-session.md
│   ├── analyze-excel-business.md
│   └── guild.md
├── sessions/                  # (自動作成) レガシーセッション
├── session-data/              # (自動作成) セッションデータ
└── skills/
    └── learned/               # (自動作成) 学習スキル
```

## プロジェクト固有の設定

各プロジェクトの `.claude/` ディレクトリにプロジェクト固有の設定を配置する:

```
project/.claude/
├── settings.json          # プロジェクトパーミッション（git管理）
├── settings.local.json    # 個人パーミッション（.gitignore）
├── agents/                # エージェント定義
├── commands/              # プロジェクトコマンド
├── skills/                # プロジェクトスキル
├── examples/              # コードパターン例
├── hooks/                 # プロジェクトフック
└── business-info/         # 業務制約情報
```

## カスタマイズ

### パーミッションの追加

`~/.claude/settings.json` の `permissions.allow` に追加:

```json
{
  "permissions": {
    "allow": [
      "Bash(docker:*)",
      "Bash(kubectl:*)",
      "Skill(your-skill)"
    ]
  }
}
```

### プラグインのインストール

```bash
claude plugins install company@cc-company
```

## アーキテクチャ

### 2層構造

1. **グローバル層** (`~/.claude/`) - このリポジトリで管理
   - 全プロジェクト共通のフック・コマンド・設定
   - `setup.sh` / `setup.ps1` でインストール

2. **プロジェクト層** (`project/.claude/`) - 各プロジェクトリポジトリで管理
   - プロジェクト固有のエージェント・コマンド・スキル
   - `settings.local.json` は `.gitignore` に追加推奨

### セッション管理フロー

```
セッション開始
  ↓
SessionStart フック → session-start.js
  ↓ (前回のサマリーをコンテキストに注入)
作業中...
  ↓
Stop フック → session-end.js
  ↓ (トランスクリプトを解析してサマリーを保存)
セッション終了
  ↓
次回セッション開始時に前回のサマリーを自動ロード
```
