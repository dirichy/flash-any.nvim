# ⚡ flash-any.nvim

[English](README.md) · [日本語](README.ja.md) · [한국어](README.ko.md)

> `main` 的配置方式与旧版不兼容。
> 旧版请查看 [master 分支 README](https://github.com/dirichy/flash-any.nvim/blob/master/README.zh-CN.old.md)。

用熟悉的拼写或名称，跳转到中文、日文、韩文、数学符号、图标和 Emoji。
基于 [flash.nvim](https://github.com/folke/flash.nvim)，支持在一次搜索中混用多种编码。

![多语言、数学符号与 Emoji 混合搜索](https://github.com/dirichy/flash-any.nvim/releases/download/demos/demo.gif)

[高清 MP4](https://github.com/dirichy/flash-any.nvim/releases/download/demos/demo.mp4)

## 安装与配置

需要 Neovim **0.11+**、[flash.nvim](https://github.com/folke/flash.nvim) 和 C 编译器（GCC 或 Clang）。
Windows 请使用与 Neovim 架构一致的 MinGW-w64 GCC，并确保 `gcc` 在 PATH 中。
首次使用时会自动构建，请等待完成后再使用所选 source；更新插件后重启 Neovim。

### Source 索引

source 决定可以用哪些编码搜索文字。`latin` 已内置，其他 source 按需安装；
安装方式和专属选项见对应仓库。

| 类别 | Source |
| --- | --- |
| 拉丁字母 | `latin`（内置） |
| 中文 | [拼音 / 双拼](https://github.com/dirichy/flash-any-pinyin.nvim) · [虎码](https://github.com/dirichy/flash-any-tiger.nvim) · [五笔 86](https://github.com/dirichy/flash-any-wubi86.nvim) |
| 日文 | [日语罗马音](https://github.com/dirichy/flash-any-japanese.nvim) |
| 韩文 | [韩文两套式键位](https://github.com/dirichy/flash-any-korean.nvim) |
| 符号与图标 | [LaTeX](https://github.com/dirichy/flash-any-latex.nvim) · [Emoji](https://github.com/dirichy/flash-any-emoji.nvim) · [Nerd Font](https://github.com/dirichy/flash-any-nerdfont.nvim) |

### lazy.nvim 配置

下面的 lazy.nvim 配置启用演示中的全部 source，并设置跳转、远程操作和搜索按键：

```lua
{
  "dirichy/flash-any.nvim",
  branch = "main",
  version = false,
  -- 若希望按键时再加载，可改为 lazy = true；首次使用可能需要等待构建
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
  -- 按需选择 source，并从 dependencies 中删去不用的插件；更多 source 见上方索引
  opts = { sources = { "latin", "pinyin", "japanese", "korean", "nerdfont", "latex", "emoji" }, char = true },
  keys = {
    { "s", mode = { "n", "x", "o" }, function() require("flash-any").jump() end },
    { "r", mode = "o", function() require("flash-any").remote() end },
    { "r", mode = "x", function() require("flash-any").move() end },
    { "R", mode = "x", function() require("flash-any").move({ after = true }) end },
    -- 以下为可选搜索按键，与原生搜索的配合方式见下文“搜索模式”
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
    -- 使用 lazy = true 时，让 f/F/t/T 也能触发插件加载
    { "f", mode = { "n", "x", "o" } },
    { "F", mode = { "n", "x", "o" } },
    { "t", mode = { "n", "x", "o" } },
    { "T", mode = { "n", "x", "o" } },
  },
}
```

`<leader>/` 和 `n/N/gn/gN` 用于[搜索模式](#搜索模式)，可按需删除。
默认会在确认查询后清空原生搜索寄存器，具体行为见[重复搜索与原生按键](#重复搜索与原生按键)。

更多 source 见上方的 [Source 索引](#source-索引)。按需删去不用的依赖和 `sources` 项；
使用其他 source 时，添加对应插件依赖，
并将 source 名称加入 `sources`；例如虎码使用 `dirichy/flash-any-tiger.nvim` 和 `"tiger"`。
Nerd Font 图标需要终端使用相应字体。

使用其他插件管理器时，先加载 Flash 和所选 source，再调用 setup 并配置按键。
下面是只启用字面匹配的最小配置；`sources = { "latin" }` 还可匹配拉丁字母变体：

```lua
require("flash-any").setup({ sources = {} })
vim.keymap.set({ "n", "x", "o" }, "s", function() require("flash-any").jump() end)
```

每次启动只需调用一次 `setup()`。修改配置后重启 Neovim。
Flash 的 `labels`、`search`、`jump` 等选项可以传给 setup，也可在单次调用时覆盖：

```lua
require("flash-any").jump({ jump = { pos = "end" } })
```

`sources`、`binary` 和 `char` 只在 setup 中配置。自定义标签使用 `labels`；
`matcher` 和 `labeler` 由插件管理，不能覆盖。

### 搬动选中文字

Visual 模式 `r` 用 Flash 搜索落点，把选中文字搬到匹配内容之前；`R` 放到匹配内容之后。
整行选区分别放到目标行上方、下方；字符和矩形选区保留原来的类型。
完成后回到 Normal 模式，同一 buffer 的删除和插入可按一次 `u` 撤销。
支持跨窗口、跨 buffer，跨 buffer 需分别撤销。
取消或落点位于原选区内时保留选区和原文，不覆盖寄存器。

接口为 `require("flash-any").move(opts)`，`opts.after` 默认为 `false`，其余参数为单次 Flash 选项。
搜索使用 setup 中配置的 source；移动所需的 `action` 和 `jump.autojump` 由接口控制。

## 用法

按 `s`，输入查询，再按目标旁的标签跳转。上面的配置支持以下写法：

| 例子 | 缓冲区文字 | 查询 |
| --- | --- | --- |
| 拉丁字母变体 | café | `cafe` |
| 中文拼音 | 中文 | `zhongwen` |
| 日语罗马音 | 食べる | `taberu` |
| 韩文键位 | 한글 | `gksrmf` |
| Nerd Font 图标 |  | `vim` |
| LaTeX 数学符号 | ∞ | `infty` |
| Emoji | 🚀 | `rocket` |
| 混输 | café 中文 한글 食べる  ∞ 🚀 | `cafe zw gksrmf taberu vim infty rocket` |

混输中的 zw 是中文简拼，空格按 ASCII 原样输入。也可以混用完整拼音和首字母；
简拼只取首字母，例如“输”是 s，不是 sh。双拼及其他码表选项见对应 source 文档。
如果预期位置还没有标签，或多个匹配重叠，可以继续输入以缩小范围。

按 `dr`，搜索目标并选择标签，再输入 `iW`，可删除远处单词并返回原位置；
改用 `yr` 则复制。`iW` 选择完整非空白词，适合包含汉字与假名的日语词。

ASCII 字面文本和内置 latin 码表遵循 Neovim 的 `ignorecase`、`smartcase` 设置，`f/F/t/T` 也一样。
开启 `ignorecase` 后忽略字母大小写；同时开启 `smartcase` 时，查询含大写字母则
区分大小写。修改选项在下次匹配时生效。

配置 `sources = { "latin" }` 后，`e` 可匹配 `é`、`é`，`o` 匹配 `ø`，`ae` 匹配
`æ`，`ss` 匹配 `ß`。大写字母保留大写编码（`É` → `E`、`Æ` → `AE`），遵循上述
`ignorecase` / `smartcase` 设置。组合重音会随字母一起匹配。
收录范围和数据来源见 [Latin 说明](docs/latin.md)。

韩文按键位匹配，不是罗马音：`gksrmf → 한글`。搜索时保持英文输入；
`rk → 가`、`Rk → 까` 严格区分，不受 `ignorecase` / `smartcase` 影响。
详见[韩文 source](https://github.com/dirichy/flash-any-korean.nvim)。

### 搜索模式

`search()` 使用相同的 sources，在当前缓冲区向前寻找最近匹配，默认遵循 `'wrapscan'` 回绕，
包含屏幕外结果。输入时预览，Enter 确认，Esc 恢复原位置；Backspace 删除输入。
没有标签，也不会在只剩一个结果时提前结束。
搜索超长行时可能出现短暂停顿。

插件提供搜索 API，不注册默认键位。上面的 lazy.nvim 示例将 `<leader>/`
映射到搜索；可自行修改或删除该项。其他插件管理器可在 setup 后映射：

```lua
vim.keymap.set("n", "<leader>/", function() require("flash-any").search() end, { desc = "Flash Any search" })
```

例如拼音配置下输入 `zhongwen` 可定位“中文”。ASCII 标点按字面匹配，不解释正则。
需要向后搜索或关闭回绕时，可以给 `search()` 传入选项，仅对本次调用生效：

```lua
require("flash-any").search({ search = { forward = false, wrap = false } })
```

#### 重复搜索与原生按键

上面的 lazy.nvim 配置已包含重复搜索按键。使用其他插件管理器时，可在 setup 后添加以下映射；
`gn/gN` 可选中下一个或上一个匹配，只需要跳转时可删去这两个键：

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

Enter 确认后，`n` 沿上次方向继续查找，`N` 反向查找；Esc 取消则保留上一次查询。
支持次数和操作符，例如 `2n`、`dn`、`dgn`，以及 `cgn` 后按 `.` 重复修改。
查询跨缓冲区保留，重复搜索从当前光标开始。

使用 `/`、`?`、`*` 或 `#` 等原生搜索后，`n/N/gn/gN` 自动切回原生搜索；
使用 flash-any 搜索后，则重复 flash-any 查询。已有这些键的映射时，可按上面的方式合并。

<details>
<summary>保留 Neovim 的原生搜索模式</summary>

flash-any 默认在确认查询后清空原生搜索寄存器 `@/`，让上述映射使用新的 flash-any 查询。
如果希望保留原生搜索模式，可设置 `clear_search_register = false`：

```lua
require("flash-any").setup({ sources = { "latin" }, clear_search_register = false })
require("flash-any").search({ clear_search_register = true }) -- 仅本次清空
-- 或保持默认 setup，仅本次保留原生模式：
require("flash-any").search({ clear_search_register = false })
```

关闭清空后，非空的原生 `@/` 仍优先，所以上述映射会继续使用原生搜索。
这适合只使用独立搜索入口，或自行设计分派规则的配置。

flash-any 查询不会写入原生搜索历史。清空 `@/` 会移除原生搜索高亮，
`/<Enter>`、`:s//…/`、搜索计数和 `Ctrl-R /` 也不能复用 flash-any 查询。

</details>

<details>
<summary>固定用 n 向前、N 向后</summary>

喜欢无论上次使用 `/` 还是 `?`，始终用 `n` 向前、`N` 向后，可用下面的映射替换
上面对应的两项。`opts.forward` 显式指定绝对方向，不改变记录的搜索方向：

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

### 字符模式 f/F/t/T

在 flash-any 的 setup 中设置 `char = true`，自动接入全部 `f/F/t/T`：

```lua
require("flash-any").setup({ sources = { "latin", "pinyin" }, char = true })
```

`fz` 可以跳到“中”（zhong）、ζ（zeta）、🦓（zebra）等编码以 z 开头的字符，以及字面 z；
具体取决于启用的 source。计数、`;`/`,` 连跳和操作符用法与 Flash 相同。
已有 Flash 配置时，先配置 Flash，再配置 flash-any。`multi_line`、`jump_labels`
和自定义按键继续生效；请勿设置 `modes.char.enabled = false`，否则会禁用字符模式。
需要手动接入时，可使用 `require("flash-any").char`，见[开发说明](docs/development.md)。
使用 lazy.nvim 时，可设置 `lazy = false` 在启动时加载；若选择按键加载，
需像上面的配置一样，在 `keys` 中声明 `f/F/t/T`，并覆盖普通、可视和操作符等待模式。

## 配置码表

在 setup 的 `sources` 中填写 source 名称即可启用；需要专属选项时，改用带 `name` 的表。
例如启用小鹤双拼，并使用 Emoji 名称的前缀匹配：

```lua
require("flash-any").setup({
  sources = {
    "latin",
    { name = "pinyin", scheme = "flypy", fuzzy = true },
    { name = "emoji", matcher = "prefix" },
  },
})
```

外部 source 插件必须在 setup 前加载。双拼、模糊音等专属选项见各 source 的文档。

`matcher` 支持 `full_code`（完整编码）、`initial`（完整编码或首字母）、
`prefix`（编码前缀）和 `letter`（完整编码，遵循大小写设置）。通常保留 source 的默认值即可。
设为 `fallback = true` 的 source 仅为前面的 source 尚未收录的文字补充编码。

### 更新码表

安装或更新 source 后，重启 Neovim。手动修改码表后，可执行以下命令重新构建：

```lua
require("flash-any").rebuild()
```

构建期间仍可使用原有码表；首次构建完成前仅支持字面匹配。构建失败时，
先运行 `:checkhealth flash-any` 检查配置和依赖，修正后再调用 `rebuild()`。

如果需要加载预先构建的码表，可在 setup 中配置 `binary = "/path/flash-any.bin"`。
导出方式和版本要求见[码表参考](docs/sources.md)。

### 自定义码表

少量自定义文字或符号可直接写入 `data`，较大的码表使用 `file`：

```lua
sources = {
  { data = { ["👩‍💻"] = { "dev", "coder" }, ["á"] = "accent", ["中国"] = "zhongguo" }, matcher = "prefix" },
  {
    file = "/path/table.dict.yaml",
    matcher = "full_code",
    -- 可选的构建时编码转换
    -- converter = "/path/converter.lua",
  },
}
```

`data` 的键可以是单个字符、完整 Emoji 或词组，值可以是一个编码或编码数组。
普通编码使用不含 NUL 的非空 ASCII 字符串。

`file` 支持 Rime、TSV、CSV、空白分隔、Fcitx 和 IBus 码表。TSV 每行写一组文字和编码，
用 Tab 分隔；同一段文字有多个编码时分行填写。
需要转换编码时，可配置 `converter`，具体用法见[码表参考](docs/sources.md)。

编写独立 source 可从[分步教程](docs/writing-sources.zh-CN.md)开始；
[演示录制说明](demos/README.md)提供录制和 README 模板。

## 匹配任意字符

从生僻汉字到数学符号和 Emoji，都可以用各自的编码搜索，并支持百万级大词典。
需要其他字符或编码方案时，欢迎[创建自己的 source 插件](docs/writing-sources.zh-CN.md)。

![可匹配任意字符](https://github.com/dirichy/flash-any.nvim/releases/download/demos/mixed-any.gif)

[观看任意字符演示（MP4）](https://github.com/dirichy/flash-any.nvim/releases/download/demos/mixed-any.mp4)

## 开发与测量

[实现与构建说明](docs/development.md) · [码表参考](docs/sources.md) ·
[性能对照](docs/comparisons.md) · [演示录制](demos/README.md)。

## 许可

项目代码为 [MIT](LICENSE)。Unicode 数据保留上游许可，见 [THIRD_PARTY.md](THIRD_PARTY.md)。
各独立 source 自行附带码表来源和许可。
