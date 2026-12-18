# ⚡ flash-any.nvim

[简体中文](README.zh-CN.md) · [日本語](README.ja.md) · [한국어](README.ko.md)

> Configuration on `main` is incompatible with the previous version.
> For the previous version, see the [master branch README](https://github.com/dirichy/flash-any.nvim/blob/master/README.old.md).

Jump to Chinese, Japanese, Korean, math symbols, icons and emoji using familiar spellings or names.
Built on [flash.nvim](https://github.com/folke/flash.nvim), with multiple encodings in a single search.

![Mixed search across languages, math symbols and emoji](https://github.com/dirichy/flash-any.nvim/releases/download/demos/demo.gif)

[HD MP4](https://github.com/dirichy/flash-any.nvim/releases/download/demos/demo.mp4)

## Installation and setup

Requires Neovim **0.11+**, [flash.nvim](https://github.com/folke/flash.nvim), and a C compiler (GCC or Clang).
On Windows, use MinGW-w64 GCC matching Neovim's architecture and ensure `gcc` is on PATH.
The first use builds automatically; wait for it to finish before using your selected sources. Restart Neovim after updates.

### Source index

Sources define the encodings you can use to search text. `latin` is built in; install other sources as needed.
Each repository documents installation and source-specific options.

| Category | Source |
| --- | --- |
| Latin letters | `latin` (built in) |
| Chinese | [Pinyin / double pinyin](https://github.com/dirichy/flash-any-pinyin.nvim) · [Tiger](https://github.com/dirichy/flash-any-tiger.nvim) · [Wubi 86](https://github.com/dirichy/flash-any-wubi86.nvim) |
| Japanese | [Romaji](https://github.com/dirichy/flash-any-japanese.nvim) |
| Korean | [Dubeolsik keyboard strokes](https://github.com/dirichy/flash-any-korean.nvim) |
| Symbols and icons | [LaTeX](https://github.com/dirichy/flash-any-latex.nvim) · [Emoji](https://github.com/dirichy/flash-any-emoji.nvim) · [Nerd Font](https://github.com/dirichy/flash-any-nerdfont.nvim) |

### lazy.nvim configuration

This lazy.nvim configuration enables all demo sources and sets up jumps, remote operations and search:

```lua
{
  "dirichy/flash-any.nvim",
  branch = "main",
  version = false,
  -- Set lazy = true to load on keypress; the first use may need time to build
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
  -- Choose sources as needed and remove unused dependencies; see the source index above
  opts = { sources = { "latin", "pinyin", "japanese", "korean", "nerdfont", "latex", "emoji" }, char = true },
  keys = {
    { "s", mode = { "n", "x", "o" }, function() require("flash-any").jump() end },
    { "r", mode = "o", function() require("flash-any").remote() end },
    { "r", mode = "x", function() require("flash-any").move() end },
    { "R", mode = "x", function() require("flash-any").move({ after = true }) end },
    -- Optional search keys; see Search mode below for native search interaction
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
    -- With lazy = true, let f/F/t/T trigger loading too
    { "f", mode = { "n", "x", "o" } },
    { "F", mode = { "n", "x", "o" } },
    { "t", mode = { "n", "x", "o" } },
    { "T", mode = { "n", "x", "o" } },
  },
}
```

`<leader>/` and `n/N/gn/gN` enable [search mode](#search-mode) and can be removed if unnecessary.
Confirming a query clears the native search register by default; see [repeating searches with native keys](#repeating-searches-with-native-keys).

See the [source index](#source-index) for more sources. Remove unused dependencies and `sources` entries.
To use another source, add its plugin dependency and name to `sources`; Tiger, for example, uses
`dirichy/flash-any-tiger.nvim` and `"tiger"`. Nerd Font icons require a suitable terminal font.

With other plugin managers, load Flash and the selected sources before calling setup and defining keys.
This minimal configuration enables literal matching only; `sources = { "latin" }` also matches Latin letter variants:

```lua
require("flash-any").setup({ sources = {} })
vim.keymap.set({ "n", "x", "o" }, "s", function() require("flash-any").jump() end)
```

Call `setup()` once per session. Restart Neovim after changing configuration.
Flash options such as `labels`, `search` and `jump` can be passed to setup or overridden for a single call:

```lua
require("flash-any").jump({ jump = { pos = "end" } })
```

Configure `sources`, `binary` and `char` in setup only. Use `labels` to customize jump labels;
`matcher` and `labeler` are managed by the plugin and cannot be overridden.

### Move selected text

In Visual mode, press `r` to find a target with Flash and move the selection before the match. Press `R` to move it after the match.
Linewise selections go above or below the target line, respectively. Characterwise and blockwise selections retain their original type.
After the move, Neovim returns to Normal mode. Within one buffer, a single `u` undoes both the deletion and the insertion.
You can move text across windows and buffers. For moves across buffers, undo in each buffer separately.
If you cancel or choose a target inside the original selection, the selection and text stay intact and registers are preserved.

Call `require("flash-any").move(opts)` to move text. `opts.after` defaults to `false`, and the remaining options apply to this Flash search only.
The search uses the sources configured in setup. The API controls `action` and `jump.autojump` for the move.

## Usage

Press `s`, type a query, then press the label beside your target. The configuration above supports these queries:

| Example | Buffer text | Query |
| --- | --- | --- |
| Latin variants | café | `cafe` |
| Chinese pinyin | 中文 | `zhongwen` |
| Japanese romaji | 食べる | `taberu` |
| Korean keyboard strokes | 한글 | `gksrmf` |
| Nerd Font icon |  | `vim` |
| LaTeX math symbol | ∞ | `infty` |
| Emoji | 🚀 | `rocket` |
| Mixed input | café 中文 한글 食べる  ∞ 🚀 | `cafe zw gksrmf taberu vim infty rocket` |

Here, `zw` is abbreviated pinyin, and spaces are typed literally. Full pinyin and initials can be mixed;
initials use only the first letter, so 输 is `s`, not `sh`. See each source's documentation for double pinyin and other options.
If the expected target has no label or matches overlap, keep typing to narrow the results.

Press `dr`, search for a target and choose its label, then type `iW` to delete a distant word and return to your original position.
Use `yr` to copy instead. `iW` selects a complete whitespace-delimited word, useful for Japanese words containing kanji and kana.

ASCII literals and the built-in latin source follow Neovim's `ignorecase` and `smartcase`, including in `f/F/t/T`.
With `ignorecase`, case is ignored; adding `smartcase` makes queries containing uppercase letters case-sensitive.
Option changes take effect on the next match.

With `sources = { "latin" }`, `e` matches `é` and `é`, `o` matches `ø`, `ae` matches `æ`, and `ss` matches `ß`.
Uppercase letters retain uppercase codes (`É` → `E`, `Æ` → `AE`), following the same case options.
Combining accents are matched with their letter. See [Latin coverage and data sources](docs/latin.md).

Korean uses keyboard strokes, not romanization: `gksrmf → 한글`. Keep your input in English while searching.
`rk → 가` and `Rk → 까` remain distinct regardless of `ignorecase` / `smartcase`.
See the [Korean source](https://github.com/dirichy/flash-any-korean.nvim).

### Search mode

`search()` uses the same sources to find the next match in the current buffer, including offscreen results.
It follows `wrapscan` by default. Typing previews results; Enter confirms, Esc restores the original position, and Backspace deletes input.
There are no labels, and a single remaining result does not end the search early.
Very long lines may cause brief pauses.

The plugin provides search APIs without default keymaps. The lazy.nvim example above maps `<leader>/` to search;
change or remove it as needed. With other plugin managers, add this mapping after setup:

```lua
vim.keymap.set("n", "<leader>/", function() require("flash-any").search() end, { desc = "Flash Any search" })
```

For example, `zhongwen` finds 中文 with pinyin enabled. ASCII punctuation is literal, not a regular expression.
To search backward or disable wrapping for one call, pass options to `search()`:

```lua
require("flash-any").search({ search = { forward = false, wrap = false } })
```

#### Repeating searches with native keys

The lazy.nvim configuration above includes repeat keys. With other plugin managers, add these mappings after setup.
`gn/gN` select the next or previous match; omit them if you only need jumps:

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

After Enter confirms a query, `n` continues in the last direction and `N` reverses it; Esc preserves the previous query.
Counts and operators work too, including `2n`, `dn`, `dgn`, and `cgn` followed by `.` to repeat the edit.
Queries persist across buffers; repeats start at the current cursor.

After native searches such as `/`, `?`, `*` or `#`, `n/N/gn/gN` automatically use native search again.
After a flash-any search, they repeat the flash-any query. Merge existing mappings using the same approach.

<details>
<summary>Keep Neovim's native search pattern</summary>

By default, confirming a flash-any query clears the native search register `@/` so these mappings use the new query.
To retain the native pattern, set `clear_search_register = false`:

```lua
require("flash-any").setup({ sources = { "latin" }, clear_search_register = false })
require("flash-any").search({ clear_search_register = true }) -- Clear only for this call
-- Or keep setup defaults and retain the native pattern for this call:
require("flash-any").search({ clear_search_register = false })
```

When clearing is disabled, a nonempty native `@/` still takes priority, so these mappings continue using native search.
This suits configurations that use a separate search entry or their own dispatch rules.

Flash-any queries are not added to native search history. Clearing `@/` removes native search highlighting;
`/<Enter>`, `:s//…/`, search counts and `Ctrl-R /` cannot reuse flash-any queries.

</details>

<details>
<summary>Always use n forward and N backward</summary>

To make `n` always go forward and `N` backward regardless of whether the last search used `/` or `?`,
replace the corresponding two mappings with these. `opts.forward` sets an absolute direction without changing the saved direction:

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

### Character motions f/F/t/T

Set `char = true` in flash-any setup to enable all `f/F/t/T` motions:

```lua
require("flash-any").setup({ sources = { "latin", "pinyin" }, char = true })
```

`fz` can jump to 中 (zhong), ζ (zeta), 🦓 (zebra), and literal z, depending on the enabled sources.
Counts, `;`/`,` repeats and operators work as in Flash.
Configure Flash before flash-any if you use both. Existing `multi_line`, `jump_labels` and custom keys remain active;
`modes.char.enabled = false` disables character motions.
For manual integration, use `require("flash-any").char`; see the [development guide](docs/development.md).
With lazy.nvim, use `lazy = false` to load at startup, or declare `f/F/t/T` in `keys` for normal, visual
and operator-pending modes as above to load on demand.

## Configure tables

Add source names to setup's `sources` list. For source-specific options, use a table with `name`.
For example, enable Flypy double pinyin and prefix matching for emoji names:

```lua
require("flash-any").setup({
  sources = {
    "latin",
    { name = "pinyin", scheme = "flypy", fuzzy = true },
    { name = "emoji", matcher = "prefix" },
  },
})
```

Load external source plugins before setup. Each source documents its own options, such as double pinyin and fuzzy spelling.

`matcher` supports `full_code` (complete codes), `initial` (complete codes or initials),
`prefix` (code prefixes), and `letter` (complete codes following case options). Usually, keep the source's default.
A source with `fallback = true` only supplies codes for text not covered by earlier sources.

### Update tables

Restart Neovim after installing or updating a source. After manually editing a table, rebuild it with:

```lua
require("flash-any").rebuild()
```

Existing tables remain usable during rebuilding; before the first build completes, only literal matching is available.
If a build fails, run `:checkhealth flash-any`, fix configuration or dependency issues, then call `rebuild()` again.

To load a prebuilt table, set `binary = "/path/flash-any.bin"` in setup.
See the [table reference](docs/sources.md) for exporting and version requirements.

### Custom tables

Use `data` for a few custom text entries or symbols, and `file` for larger tables:

```lua
sources = {
  { data = { ["👩‍💻"] = { "dev", "coder" }, ["á"] = "accent", ["中国"] = "zhongguo" }, matcher = "prefix" },
  {
    file = "/path/table.dict.yaml",
    matcher = "full_code",
    -- Optional code conversion
    -- converter = "/path/converter.lua",
  },
}
```

Keys in `data` can be characters, complete emoji or phrases; values can be a code string or an array of codes.
Ordinary codes must be nonempty ASCII strings without NUL.

`file` accepts Rime, TSV, CSV, whitespace-separated, Fcitx and IBus tables. Each TSV row contains text and a code,
separated by a tab; use separate rows for multiple codes for the same text.
Set `converter` when codes need conversion; see the [table reference](docs/sources.md).

To create a source plugin, start with the [step-by-step guide](docs/writing-sources.md).
The [recording guide](demos/README.md) includes recording and README templates.

## Match any character

From rare ideographs to math symbols and emoji, search using their own encodings, with support for million-entry dictionaries.
For other characters or encoding schemes, [create your own source plugin](docs/writing-sources.md).

![Match any character](https://github.com/dirichy/flash-any.nvim/releases/download/demos/mixed-any.gif)

[Watch the all-source demo (MP4)](https://github.com/dirichy/flash-any.nvim/releases/download/demos/mixed-any.mp4)

## Development and measurement

[Implementation and builds](docs/development.md) · [Table reference](docs/sources.md) ·
[Performance comparisons](docs/comparisons.md) · [Demo recording](demos/README.md).

## License

Project code is [MIT](LICENSE). Unicode data retains its upstream licenses; see [THIRD_PARTY.md](THIRD_PARTY.md).
Each external source provides its own table provenance and license.
