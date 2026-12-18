# ⚡ flash-any.nvim

[English](README.md) · [简体中文](README.zh-CN.md) · [한국어](README.ko.md)

> `main` の設定方法は旧版と互換性がありません。
> 旧版については [master の README](https://github.com/dirichy/flash-any.nvim/blob/master/README.old.md) を参照してください。

使い慣れた綴りや名前で、中国語・日本語・韓国語・数学記号・アイコン・Emoji にジャンプします。
[flash.nvim](https://github.com/folke/flash.nvim) を使い、一度の検索で複数の入力方式を組み合わせられます。

![多言語・数学記号・Emoji の混在検索](https://github.com/dirichy/flash-any.nvim/releases/download/demos/demo.gif)

[高画質 MP4](https://github.com/dirichy/flash-any.nvim/releases/download/demos/demo.mp4)

## インストールと設定

Neovim **0.11+**、[flash.nvim](https://github.com/folke/flash.nvim)、C コンパイラ（GCC または Clang）が必要です。
Windows では Neovim と同じアーキテクチャの MinGW-w64 GCC を使い、`gcc` を PATH に追加してください。
初回は自動でビルドします。選んだ source は完了後に使えます。更新後は Neovim を再起動してください。

### Source 一覧

source は文字を検索するための入力方式を提供します。`latin` は内蔵、その他は必要に応じてインストールします。
インストール方法と専用オプションは各リポジトリを参照してください。

| 分類 | Source |
| --- | --- |
| ラテン文字 | `latin`（内蔵） |
| 中国語 | [拼音 / 双拼](https://github.com/dirichy/flash-any-pinyin.nvim) · [虎碼](https://github.com/dirichy/flash-any-tiger.nvim) · [五筆 86](https://github.com/dirichy/flash-any-wubi86.nvim) |
| 日本語 | [ローマ字](https://github.com/dirichy/flash-any-japanese.nvim) |
| 韓国語 | [두벌식 キー配列](https://github.com/dirichy/flash-any-korean.nvim) |
| 記号とアイコン | [LaTeX](https://github.com/dirichy/flash-any-latex.nvim) · [Emoji](https://github.com/dirichy/flash-any-emoji.nvim) · [Nerd Font](https://github.com/dirichy/flash-any-nerdfont.nvim) |

### lazy.nvim の設定

デモの全 source と、ジャンプ・リモート操作・検索キーを有効にする設定です。

```lua
{
  "dirichy/flash-any.nvim",
  branch = "main",
  version = false,
  -- キー入力時にロードするなら lazy = true。初回は構築を待つ場合があります
  lazy = false,
  dependencies = {
    "folke/flash.nvim",
    "dirichy/flash-any-pinyin.nvim",
    "dirichy/flash-any-japanese.nvim",
    "dirichy/flash-any-korean.nvim",
    "dirichy/flash-any-nerdfont.nvim",
    "dirichy/flash-any-latex.nvim",
    "dirichy/flash-any-emoji.nvim",
  },
  -- source と依存プラグインを必要に応じて選択。上の Source 一覧を参照
  opts = { sources = { "latin", "pinyin", "japanese", "korean", "nerdfont", "latex", "emoji" }, char = true },
  keys = {
    { "s", mode = { "n", "x", "o" }, function() require("flash-any").jump() end },
    { "r", mode = "o", function() require("flash-any").remote() end },
    { "r", mode = "x", function() require("flash-any").move() end },
    { "R", mode = "x", function() require("flash-any").move({ after = true }) end },
    -- 任意の検索キー。標準検索との関係は下の「検索モード」を参照
    { "<leader>/", function() require("flash-any").search() end, desc = "Flash Any search" },
    { "n", mode = { "n", "x", "o" }, expr = true, function()
      return vim.fn.getreg("/") ~= "" and "n" or "<Cmd>lua require('flash-any').search_repeat('n')<CR>"
    end },
    { "N", mode = { "n", "x", "o" }, expr = true, function()
      return vim.fn.getreg("/") ~= "" and "N" or "<Cmd>lua require('flash-any').search_repeat('N')<CR>"
    end },
    { "gn", mode = { "n", "x", "o" }, expr = true, function()
      return vim.fn.getreg("/") ~= "" and "gn" or "<Cmd>lua require('flash-any').search_repeat('gn')<CR>"
    end },
    { "gN", mode = { "n", "x", "o" }, expr = true, function()
      return vim.fn.getreg("/") ~= "" and "gN" or "<Cmd>lua require('flash-any').search_repeat('gN')<CR>"
    end },
    -- lazy = true の場合、f/F/t/T でもロードする
    { "f", mode = { "n", "x", "o" } },
    { "F", mode = { "n", "x", "o" } },
    { "t", mode = { "n", "x", "o" } },
    { "T", mode = { "n", "x", "o" } },
  },
}
```

`<leader>/` と `n/N/gn/gN` は[検索モード](#検索モード)用です。不要なら削除できます。
検索を確定すると既定で Neovim の検索レジスタを空にします。詳細は[検索の繰り返しと標準キー](#検索の繰り返しと標準キー)を参照してください。

ほかの source は [Source 一覧](#source-一覧)から選べます。不要な依存プラグインと `sources` の項目は両方削除してください。
別の source を使う場合は、対応するプラグインと source 名を追加します。
例えば虎碼は `dirichy/flash-any-tiger.nvim` と `"tiger"` です。アイコンの表示には端末で Nerd Font を使ってください。

ほかのプラグインマネージャーでは Flash と選んだ source をロードしてから setup とキー設定を行います。
次は文字そのものだけを検索する最小設定です。`sources = { "latin" }` にするとラテン文字の変種も検索できます。

```lua
require("flash-any").setup({ sources = {} })
vim.keymap.set({ "n", "x", "o" }, "s", function() require("flash-any").jump() end)
```

`setup()` は起動ごとに一度だけ呼びます。設定変更後は Neovim を再起動してください。
Flash の `labels`、`search`、`jump` などは setup に渡せるほか、呼び出しごとに上書きできます。

```lua
require("flash-any").jump({ jump = { pos = "end" } })
```

`sources`、`binary`、`char` は setup でのみ設定します。ジャンプラベルの変更には `labels` を使います。
`matcher` と `labeler` はプラグインが管理するため、上書きできません。

### 選択したテキストの移動

ビジュアルモードで `r` を押すと、Flash で移動先を検索し、選択したテキストをマッチの直前に移動できます。`R` ではマッチの直後に移動します。
行単位の選択はそれぞれ対象行の上または下に移動します。文字単位と矩形の選択は元の種類を保ちます。
移動後はノーマルモードに戻ります。同じバッファ内なら、`u` を 1 回押すと削除と挿入の両方を取り消せます。
ウィンドウやバッファをまたいで移動できます。バッファをまたいだ場合は、各バッファで個別に取り消します。
キャンセルした場合や元の選択範囲内を移動先に選んだ場合は、選択範囲とテキストが保持され、レジスタも上書きされません。

移動には `require("flash-any").move(opts)` を使います。`opts.after` の既定値は `false` で、残りのオプションは今回の Flash 検索にのみ適用されます。
検索には setup で設定した source を使います。移動に必要な `action` と `jump.autojump` は API が制御します。

## 使い方

`s` を押して検索文字列を入力し、目的の場所のラベルを押してジャンプします。上の設定では次のように検索できます。

| 例 | バッファ内の文字 | 入力 |
| --- | --- | --- |
| ラテン文字の変種 | café | `cafe` |
| 中国語の拼音 | 中文 | `zhongwen` |
| 日本語のローマ字 | 食べる | `taberu` |
| 韓国語のキー入力 | 한글 | `gksrmf` |
| Nerd Font アイコン |  | `vim` |
| LaTeX 数学記号 | ∞ | `infty` |
| Emoji | 🚀 | `rocket` |
| 混在入力 | café 中文 한글 食べる  ∞ 🚀 | `cafe zw gksrmf taberu vim infty rocket` |

`zw` は拼音の頭文字です。空白はそのまま入力します。完全な拼音と頭文字を混在させることもできます。
頭文字は最初の一文字だけなので「输」は `s` で、`sh` ではありません。双拼などの設定は各 source の文書を参照してください。
ラベルが出ない場合や候補が重なる場合は、入力を続けて絞り込めます。

`dr` を押して対象を検索し、ラベルを選んでから `iW` を入力すると、離れた単語を削除して元の位置に戻ります。
`yr` ならコピーします。`iW` は空白で区切られた単語全体を選ぶので、漢字とかなが混在する日本語にも適しています。

ASCII の文字そのものと内蔵 latin は Neovim の `ignorecase`、`smartcase` に従います。`f/F/t/T` も同様です。
`ignorecase` は大文字小文字を無視し、`smartcase` を併用すると大文字を含む検索で区別します。変更は次の検索から有効です。

`sources = { "latin" }` では `e` で `é`・`é`、`o` で `ø`、`ae` で `æ`、`ss` で `ß` を検索できます。
大文字は大文字のコード（`É` → `E`、`Æ` → `AE`）を持ち、同じ大小文字設定に従います。
結合アクセントも文字と一緒に一致します。収録範囲と出典は [Latin の説明](docs/latin.md)を参照してください。

韓国語はローマ字ではなくキー配列で検索します（`gksrmf → 한글`）。検索中は英字入力を使ってください。
`rk → 가` と `Rk → 까` は `ignorecase` / `smartcase` にかかわらず区別します。
[韓国語 source](https://github.com/dirichy/flash-any-korean.nvim)を参照してください。

### 検索モード

`search()` は同じ source を使い、画面外を含む現在のバッファで次の候補を探します。折り返しは `wrapscan` に従います。
入力中に結果をプレビューし、Enter で確定、Esc で元の位置に戻り、Backspace で入力を削除します。
ラベルは表示せず、一件に絞られても自動では終了しません。非常に長い行では一時的に遅くなることがあります。

既定の検索キーはありません。上の lazy.nvim 設定では `<leader>/` を使っています。必要に応じて変更・削除してください。
ほかのプラグインマネージャーでは setup 後に次のマッピングを追加できます。

```lua
vim.keymap.set("n", "<leader>/", function() require("flash-any").search() end, { desc = "Flash Any search" })
```

例えば拼音を有効にすると `zhongwen` で「中文」を探せます。ASCII 記号は文字どおりに扱い、正規表現にはなりません。
一度だけ逆方向に検索したり折り返しを無効にしたりする場合は、`search()` にオプションを渡します。

```lua
require("flash-any").search({ search = { forward = false, wrap = false } })
```

#### 検索の繰り返しと標準キー

上の lazy.nvim 設定には繰り返し用のキーも含まれます。ほかのプラグインマネージャーでは setup 後に次を追加してください。
`gn/gN` は次・前の候補を選択します。ジャンプだけならこの二つは省略できます。

```lua
for _, key in ipairs({ "n", "N", "gn", "gN" }) do
  vim.keymap.set({ "n", "x", "o" }, key, function()
    if vim.fn.getreg("/") ~= "" then
      return key
    end
    return ("<Cmd>lua require('flash-any').search_repeat(%q)<CR>"):format(key)
  end, { expr = true })
end
```

Enter で確定した後、`n` は前回の方向、`N` は逆方向に検索します。Esc で取り消すと前の検索が残ります。
`2n`、`dn`、`dgn`、`cgn` の後に `.` で編集を繰り返すなど、カウントやオペレーターも使えます。
検索はバッファをまたいで保持され、現在のカーソル位置から繰り返します。

`/`、`?`、`*`、`#` などの標準検索後は、`n/N/gn/gN` が標準検索に戻ります。
flash-any の検索後は flash-any の検索を繰り返します。既存のマッピングには同じ方法で組み込めます。

<details>
<summary>Neovim の標準検索パターンを保持する</summary>

既定では検索確定時に標準検索レジスタ `@/` を空にし、上のマッピングが新しい flash-any の検索を使うようにします。
標準検索パターンを保持するには `clear_search_register = false` を指定します。

```lua
require("flash-any").setup({ sources = { "latin" }, clear_search_register = false })
require("flash-any").search({ clear_search_register = true }) -- この呼び出しだけ空にする
-- または setup は既定のまま、今回だけ標準パターンを保持:
require("flash-any").search({ clear_search_register = false })
```

空にしない場合、`@/` が空でなければ上のマッピングは標準検索を優先します。
独立した検索キーを使う場合や、独自に検索を振り分ける設定に適しています。

flash-any の検索は標準検索履歴には入りません。`@/` を空にすると標準検索のハイライトも消えます。
`/<Enter>`、`:s//…/`、検索件数や `Ctrl-R /` は flash-any の検索を再利用できません。

</details>

<details>
<summary>常に n で前方、N で後方を検索する</summary>

前回が `/` でも `?` でも `n` で前方、`N` で後方に進むには、対応する二つのマッピングを次で置き換えます。
`opts.forward` は保存した検索方向を変えずに、絶対的な方向を指定します。

```lua
for _, key in ipairs({ "n", "N" }) do
  local forward = key == "n"
  vim.keymap.set({ "n", "x", "o" }, key, function()
    if vim.fn.getreg("/") ~= "" then
      return (vim.v.searchforward == 1) == forward and "n" or "N"
    end
    return ("<Cmd>lua require('flash-any').search_repeat(%q, { forward = %s })<CR>")
      :format(key, tostring(forward))
  end, { expr = true })
end
```

</details>

### f/F/t/T の文字移動

flash-any の setup に `char = true` を指定すると、`f/F/t/T` を有効にできます。

```lua
require("flash-any").setup({ sources = { "latin", "pinyin" }, char = true })
```

`fz` は有効な source に応じて「中」（zhong）、ζ（zeta）、🦓（zebra）、文字 z にジャンプできます。
カウント、`;`/`,` の繰り返し、オペレーターは Flash と同じ使い方です。
Flash の設定がある場合は先に Flash、その後に flash-any を設定します。`multi_line`、`jump_labels`、独自キーは引き続き使えます。
`modes.char.enabled = false` は文字移動を無効にします。
手動で接続する場合は `require("flash-any").char` を使えます。[開発説明](docs/development.md)を参照してください。
lazy.nvim では `lazy = false` で起動時にロードできます。キー入力でロードする場合は、上の例と同様に
`keys` に通常・ビジュアル・オペレーター待機モードの `f/F/t/T` を登録します。

## 辞書の設定

setup の `sources` に source 名を追加します。専用オプションを指定する場合は `name` を持つテーブルを使います。
例えば小鶴双拼と、Emoji 名の前方一致を有効にするには次のように設定します。

```lua
require("flash-any").setup({
  sources = {
    "latin",
    { name = "pinyin", scheme = "flypy", fuzzy = true },
    { name = "emoji", matcher = "prefix" },
  },
})
```

外部 source は setup より前にロードしてください。双拼・曖昧音などの専用オプションは各 source の文書を参照してください。

`matcher` は `full_code`（完全コード）、`initial`（完全コードまたは頭文字）、`prefix`（コードの前方一致）、
`letter`（大小文字設定に従う完全コード）を選べます。通常は source の既定値を使います。
`fallback = true` は、それ以前の source に収録されていない文字にだけコードを追加します。

### 辞書の更新

source のインストール・更新後は Neovim を再起動してください。辞書を手動編集した場合は、次で再構築できます。

```lua
require("flash-any").rebuild()
```

再構築中も既存の辞書を使えます。初回構築が終わるまでは文字そのものだけが検索対象です。
構築に失敗したら `:checkhealth flash-any` を実行し、設定や依存関係を修正してから `rebuild()` を呼んでください。

構築済み辞書を使う場合は setup に `binary = "/path/flash-any.bin"` を指定できます。
出力方法とバージョン要件は[辞書リファレンス](docs/sources.md)を参照してください。

### 独自の辞書

少量の独自文字や記号は `data`、大きな辞書は `file` を使います。

```lua
sources = {
  { data = { ["👩‍💻"] = { "dev", "coder" }, ["á"] = "accent", ["中国"] = "zhongguo" }, matcher = "prefix" },
  {
    file = "/path/table.dict.yaml",
    matcher = "full_code",
    -- 必要ならコードを変換
    -- converter = "/path/converter.lua",
  },
}
```

`data` のキーは単一文字・完全な Emoji・語句、値はコード文字列またはその配列です。
通常のコードは NUL を含まない空でない ASCII 文字列です。

`file` は Rime、TSV、CSV、空白区切り、Fcitx、IBus の辞書を読み込めます。TSV は一行に文字とコードを Tab で区切って記入します。
同じ文字に複数コードがある場合は行を分けます。変換が必要なら `converter` を指定します。[辞書リファレンス](docs/sources.md)を参照してください。

独立 source の作成は[ステップ別ガイド](docs/writing-sources.md)から始められます。
[録画の説明](demos/README.md)には録画方法と README テンプレートがあります。

## 任意の文字を検索

珍しい漢字から数学記号・Emoji まで、それぞれのコードで検索でき、百万件規模の辞書にも対応します。
ほかの文字や入力方式が必要なら、[独自の source プラグインを作成](docs/writing-sources.md)できます。

![任意の文字を検索](https://github.com/dirichy/flash-any.nvim/releases/download/demos/mixed-any.gif)

[全 source のデモを見る（MP4）](https://github.com/dirichy/flash-any.nvim/releases/download/demos/mixed-any.mp4)

## 開発と計測

[実装とビルド](docs/development.md) · [辞書リファレンス](docs/sources.md) ·
[性能比較](docs/comparisons.md) · [デモ録画](demos/README.md)。

## ライセンス

コードは [MIT](LICENSE) です。Unicode データは元のライセンスに従います。[THIRD_PARTY.md](THIRD_PARTY.md)を参照してください。
各 source は辞書の出典とライセンスを同梱します。
