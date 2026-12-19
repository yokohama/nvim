# Neovim設定ドキュメント

## CLAUDE AIアシスタント重要な指示事項

**絶対に守るべき回答原則：**
1. **確実でない情報は推測で答えない** - 「確認が必要です」と正直に伝える
2. **実際の環境での検証を優先する** - 推測ではなく事実に基づいて回答する

**特に注意すべき点：**
- プラグインの設定や機能について不明な点があれば、実際のファイルを確認してから回答
- Gitステータスアイコンなどの具体的な意味について、環境で実際に確認してから説明

## 概要

このリポジトリは、Neovimエディタの個人設定を管理するためのものです。設定は[lazy.nvim](https://github.com/folke/lazy.nvim)プラグインマネージャを使用して整理されており、モジュール化された構造になっています。

## ディレクトリ構造

```
~/.config/nvim/
├── init.lua                  # メイン設定ファイル
├── lazy-lock.json            # プラグインのバージョンロック
└── lua/
    ├── core/                 # 基本設定
    │   ├── clipboard.lua     # クリップボード関連設定
    │   ├── indent.lua        # インデント関連設定
    │   ├── keymaps.lua       # キーマッピング
    │   ├── options.lua       # Vimの基本オプション
    │   ├── terminal.lua      # ターミナル関連設定
    │   └── ui.lua            # UI関連設定
    ├── plugins/              # プラグイン設定
    │   ├── gruvbox.lua       # カラーテーマ
    │   ├── image.lua         # 画像表示
    │   ├── indent-blankline.lua # インデントガイド
    │   ├── lsp.lua           # 言語サーバープロトコル
    │   ├── lualine.lua       # ステータスライン
    │   ├── noice.lua         # UI置換（メッセージ/コマンドライン/ポップアップメニュー）
    │   ├── nvim-tree.lua     # ファイルエクスプローラ
    │   ├── smear-cursor.lua  # カーソル効果
    │   ├── telescope.lua     # ファジーファインダー
    │   ├── toggleterm.lua    # ターミナル管理（フロート/Run Command含む）
    │   ├── treesitter.lua    # 構文解析
    │   ├── trouble.lua       # 診断・リスト表示
    │   ├── undo-glow.lua     # Undo履歴視覚化
    │   ├── vim-slim.lua      # Slimテンプレート対応
    │   └── web-devicons.lua  # アイコン表示
    └── yokohama/             # 個人拡張モジュール
        ├── img-paste.lua     # 画像貼り付け（WSL/macOS対応）
        ├── mark-text-exe.lua # Markdownビューア連携（Windows）
        ├── md.lua            # Markdownプレビュー（mcat使用、:Md）
        ├── mmdview.lua       # Mermaidダイアグラム表示
        ├── ors.lua           # OreshicRecord検索UI（:Ors）
        ├── pentest-memo.lua  # ペンテスト用メモウィンドウ
        └── shortcut-help.lua # ショートカットキーヘルプ表示
```

**無効化中のプラグイン（.disable）：**
- `diagram.lua.disable` — ダイアグラム描画
- `render-markdown.lua.disable` — Markdown表示強化

## 主要な機能

### 基本設定 (core)

- **options.lua**: スワップファイルなし、永続的なundo、TrueColorサポートなど基本的なVimオプション
- **keymaps.lua**: ウィンドウ移動やファイルツリー表示などのキーマッピング
- **ui.lua**: ユーザーインターフェース関連の設定
- **indent.lua**: インデント表示と動作の設定
- **clipboard.lua**: システムクリップボードとの連携設定
- **terminal.lua**: 内蔵ターミナルの設定

### プラグイン (plugins)

- **gruvbox.lua**: Gruvboxカラーテーマ
- **image.lua**: 画像表示
- **indent-blankline.lua**: インデントガイド表示
- **lsp.lua**: LSP設定、nvim-cmp補完
- **lualine.lua**: ステータスライン
- **noice.lua**: メッセージ/コマンドライン/ポップアップメニューのUI置換。シェルコマンド出力のsplit表示対応
- **nvim-tree.lua**: ファイルエクスプローラ（Claude area対応）
- **smear-cursor.lua**: カーソル移動エフェクト
- **telescope.lua**: ファジーファインダー
- **toggleterm.lua**: フローティングターミナル管理。,tで通常ターミナル、,rcでRun Command（コマンド実行用）。Ctrl+]でターミナル間サイクル、Ctrl+\でトグル。ビジュアル選択+,rcでコマンド送信
- **treesitter.lua**: 構文解析・ハイライト
- **trouble.lua**: 診断情報・リスト表示
- **undo-glow.lua**: Undo操作の視覚化
- **vim-slim.lua**: Slimテンプレートのシンタックス対応
- **web-devicons.lua**: ファイルタイプアイコン

### 個人拡張 (yokohama)

- **img-paste.lua**: クリップボード画像をファイルに保存・挿入（WSL/macOS対応）
- **mark-text-exe.lua**: WindowsのMarkdown Viewerでプレビュー表示
- **md.lua**: mcatを使ったMarkdownプレビュー（:Md）
- **mmdview.lua**: Mermaidダイアグラムのフロート表示
- **ors.lua**: OreshicRecord検索のフローティングUI（:Ors）。query/command/track/writeupタブ、h/lでタブ切替、jkでエリア移動、oでMarkdown表示
- **pentest-memo.lua**: 左下固定表示のペンテスト用メモウィンドウ
- **shortcut-help.lua**: mcatでショートカットキーヘルプを表示

## 初期化プロセス

1. リーダーキーを`,`に設定
2. lazy.nvimプラグインマネージャのセットアップ
3. プラグイン設定の読み込み
4. 基本設定モジュールの読み込み
5. 個人拡張モジュール（yokohama）の読み込み

## カスタマイズ

新しいプラグインを追加するには、`lua/plugins/`ディレクトリに新しいLuaファイルを作成し、lazy.nvimの形式に従って設定を記述します。基本設定を変更するには、`lua/core/`ディレクトリ内の対応するファイルを編集します。個人拡張は`lua/yokohama/`に配置し、`init.lua`でrequireします。
