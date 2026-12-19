# nvimtree上に、`,iv` コマンドを追加

1. windowsのクリップボードの画像を一時ファイルに保存
powershell.exe -command 'Add-Type -AssemblyName System.Windows.Forms; [System.Windows.Forms.Clipboard]::GetImage().Save("C:\temp\clip.png")'

2. nvimtree上で、`,iv`を実行されたホルダに`{timestamp}.png`でファイル移動


!tor-browser --allow-remote --new-tab https://duckduckgogg42xjoc72x3sjasowoarfbgcmvfimaftt6twagswzczad.onion
https://duckduckgogg42xjoc72x3sjasowoarfbgcmvfimaftt6twagswzczad.onion
  

個人PCに未反映
# 大量のエラー対応

## 2026-12-13: treesitter + image.nvim エラー修正

### 症状
- markdownファイルを開くと `attempt to call method 'range' (a nil value)` エラーが大量発生
- treesitter の languagetree.lua / image.nvim の markdown integration が原因

### 原因
- `nvim-treesitter` の `branch = "master"` を指定していたが、master ブランチはアーカイブ済み
- Neovim 0.12 の treesitter API変更に master ブランチが追従しておらず、ノードの `range` メソッドが nil になっていた

### 実施した作業
1. `lua/plugins/treesitter.lua` の `branch` を `"master"` → `"main"` に変更
2. `:Lazy update nvim-treesitter` でプラグイン更新
3. 36個中8個のパーサーがインストール失敗（リポジトリのブランチ名変更に伴うディレクトリ名不一致）
   - 失敗: jsonc, git_config, lua, dockerfile, markdown_inline, markdown, gitignore, terraform
4. `:TSInstall!` で失敗した8パーサーを強制再インストール

### 追加対応1: treesitter.lua を新API（main ブランチ）に書き換え
- main ブランチでは `require("nvim-treesitter.configs")` が廃止
- `require("nvim-treesitter").setup()` + 手動で未インストールパーサーをチェック・インストールする形に変更
- Neovim 0.12 では highlight/indent が本体組み込みのため、設定から削除
- textobjects も元々 disabled だったため削除
- dependencies の nvim-treesitter-textobjects も削除

### 追加対応2: tree-sitter CLI のインストール
- main ブランチではパーサーのコンパイルに `tree-sitter` CLI が必須
- `npm install -g tree-sitter-cli` で tree-sitter 0.27.2 をインストール
- Neovim再起動後、全パーサーが正常にコンパイルされることを確認

### 状態: 完了

