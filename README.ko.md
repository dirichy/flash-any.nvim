# ⚡ flash-any.nvim

[English](README.md) · [简体中文](README.zh-CN.md) · [日本語](README.ja.md)

> `main`의 설정 방식은 이전 버전과 호환되지 않습니다.
> 이전 버전은 [master 브랜치 README](https://github.com/dirichy/flash-any.nvim/blob/master/README.old.md)를 참고하세요.

익숙한 철자나 이름으로 중국어, 일본어, 한글, 수학 기호, 아이콘과 Emoji로 이동합니다.
[flash.nvim](https://github.com/folke/flash.nvim)을 기반으로 하며 한 번의 검색에서 여러 입력 방식을 섞어 쓸 수 있습니다.

![여러 언어, 수학 기호와 Emoji 혼합 검색](https://github.com/dirichy/flash-any.nvim/releases/download/demos/demo.gif)

[고화질 MP4](https://github.com/dirichy/flash-any.nvim/releases/download/demos/demo.mp4)

## 설치와 설정

Neovim **0.11+**, [flash.nvim](https://github.com/folke/flash.nvim), C 컴파일러(GCC 또는 Clang)가 필요합니다.
Windows에서는 Neovim과 아키텍처가 같은 MinGW-w64 GCC를 사용하고 `gcc`를 PATH에 추가하세요.
처음 사용하면 자동으로 빌드합니다. 완료 후 선택한 source를 사용할 수 있습니다. 업데이트 후에는 Neovim을 다시 시작하세요.

### Source 목록

source는 문자를 검색할 입력 코드를 제공합니다. `latin`은 내장되어 있으며 나머지는 필요에 따라 설치합니다.
설치 방법과 전용 옵션은 각 저장소를 참고하세요.

| 분류 | Source |
| --- | --- |
| 라틴 문자 | `latin` (내장) |
| 중국어 | [병음 / 솽핀](https://github.com/dirichy/flash-any-pinyin.nvim) · [Tiger](https://github.com/dirichy/flash-any-tiger.nvim) · [Wubi 86](https://github.com/dirichy/flash-any-wubi86.nvim) |
| 일본어 | [로마자](https://github.com/dirichy/flash-any-japanese.nvim) |
| 한국어 | [두벌식 키 입력](https://github.com/dirichy/flash-any-korean.nvim) |
| 기호와 아이콘 | [LaTeX](https://github.com/dirichy/flash-any-latex.nvim) · [Emoji](https://github.com/dirichy/flash-any-emoji.nvim) · [Nerd Font](https://github.com/dirichy/flash-any-nerdfont.nvim) |

### lazy.nvim 설정

다음 설정은 데모의 모든 source와 이동, 원격 작업 및 검색 키를 활성화합니다.

```lua
{
  "dirichy/flash-any.nvim",
  branch = "main",
  version = false,
  -- 키 입력 시 로드하려면 lazy = true. 첫 사용 시 빌드를 기다릴 수 있습니다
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
  -- source와 의존성은 필요에 따라 선택하세요. 위 Source 목록 참고
  opts = { sources = { "latin", "pinyin", "japanese", "korean", "nerdfont", "latex", "emoji" }, char = true },
  keys = {
    { "s", mode = { "n", "x", "o" }, function() require("flash-any").jump() end },
    { "r", mode = "o", function() require("flash-any").remote() end },
    { "r", mode = "x", function() require("flash-any").move() end },
    { "R", mode = "x", function() require("flash-any").move({ after = true }) end },
    -- 선택 검색 키. 기본 검색과의 관계는 아래 검색 모드 참고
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
    -- lazy = true일 때 f/F/t/T로도 로드
    { "f", mode = { "n", "x", "o" } },
    { "F", mode = { "n", "x", "o" } },
    { "t", mode = { "n", "x", "o" } },
    { "T", mode = { "n", "x", "o" } },
  },
}
```

`<leader>/`와 `n/N/gn/gN`은 [검색 모드](#검색-모드)에 사용하며 필요 없으면 삭제해도 됩니다.
검색을 확정하면 기본적으로 원래 검색 레지스터를 비웁니다. [반복 검색과 기본 키](#반복-검색과-기본-키)를 참고하세요.

다른 source는 [Source 목록](#source-목록)에서 고를 수 있습니다. 사용하지 않는 의존성과 `sources` 항목을 함께 삭제하세요.
다른 source를 쓰려면 플러그인 의존성과 source 이름을 추가합니다. 예를 들어 Tiger는
`dirichy/flash-any-tiger.nvim`과 `"tiger"`를 사용합니다. 아이콘을 표시하려면 터미널에 Nerd Font를 설정하세요.

다른 플러그인 관리자에서는 Flash와 선택한 source를 로드한 뒤 setup과 키를 설정하세요.
다음은 문자 그대로의 검색만 활성화하는 최소 설정입니다. `sources = { "latin" }`은 라틴 문자 변형도 찾습니다.

```lua
require("flash-any").setup({ sources = {} })
vim.keymap.set({ "n", "x", "o" }, "s", function() require("flash-any").jump() end)
```

`setup()`은 시작할 때 한 번만 호출합니다. 설정 변경 후에는 Neovim을 다시 시작하세요.
Flash의 `labels`, `search`, `jump` 등은 setup에 전달하거나 개별 호출에서 덮어쓸 수 있습니다.

```lua
require("flash-any").jump({ jump = { pos = "end" } })
```

`sources`, `binary`, `char`는 setup에서만 설정합니다. 이동 레이블은 `labels`로 바꾸세요.
`matcher`와 `labeler`는 플러그인이 관리하므로 덮어쓸 수 없습니다.

### 선택한 텍스트 옮기기

비주얼 모드에서 `r`을 누르면 Flash로 대상을 검색해 선택한 텍스트를 일치 항목 바로 앞으로 옮깁니다. `R`을 누르면 바로 뒤로 옮깁니다.
줄 단위 선택은 각각 대상 줄의 위나 아래로 옮겨집니다. 문자 단위와 블록 단위 선택은 원래 유형을 유지합니다.
이동을 마치면 일반 모드로 돌아갑니다. 같은 버퍼에서는 `u`를 한 번 눌러 삭제와 삽입을 함께 되돌릴 수 있습니다.
창이나 버퍼를 넘나들며 옮길 수 있습니다. 서로 다른 버퍼 간에 옮긴 경우 각 버퍼에서 따로 되돌려야 합니다.
취소하거나 원래 선택 영역 안을 대상으로 고르면 선택 영역과 텍스트가 유지되고 레지스터도 덮어쓰지 않습니다.

텍스트를 옮기는 API는 `require("flash-any").move(opts)`입니다. `opts.after`의 기본값은 `false`이며 나머지 옵션은 이번 Flash 검색에만 적용됩니다.
검색에는 setup에서 설정한 source를 사용합니다. 이동에 필요한 `action`과 `jump.autojump`는 API가 제어합니다.

## 사용법

`s`를 누르고 검색어를 입력한 뒤 대상 옆의 레이블을 누르면 이동합니다. 위 설정으로 다음처럼 검색할 수 있습니다.

| 예 | 버퍼 내용 | 검색어 |
| --- | --- | --- |
| 라틴 문자 변형 | café | `cafe` |
| 중국어 병음 | 中文 | `zhongwen` |
| 일본어 로마자 | 食べる | `taberu` |
| 한글 키 입력 | 한글 | `gksrmf` |
| Nerd Font 아이콘 |  | `vim` |
| LaTeX 수학 기호 | ∞ | `infty` |
| Emoji | 🚀 | `rocket` |
| 혼합 입력 | café 中文 한글 食べる  ∞ 🚀 | `cafe zw gksrmf taberu vim infty rocket` |

`zw`는 병음의 첫 글자입니다. 공백은 그대로 입력합니다. 전체 병음과 첫 글자를 섞어 쓸 수도 있습니다.
첫 글자는 한 글자만 사용하므로 “输”는 `sh`가 아닌 `s`입니다. 솽핀 등은 해당 source 문서를 참고하세요.
원하는 곳에 레이블이 없거나 결과가 겹치면 계속 입력해서 범위를 좁힐 수 있습니다.

`dr`을 누르고 대상을 검색해 레이블을 고른 뒤 `iW`를 입력하면 멀리 있는 단어를 삭제하고 원래 위치로 돌아옵니다.
`yr`은 복사합니다. `iW`는 공백으로 구분된 단어 전체를 선택하므로 한자와 가나가 섞인 일본어 단어에도 적합합니다.

ASCII 문자 그대로의 검색과 내장 latin은 Neovim의 `ignorecase`, `smartcase`를 따르며 `f/F/t/T`도 같습니다.
`ignorecase`는 대소문자를 무시하고, `smartcase`를 함께 쓰면 대문자가 있는 검색어는 대소문자를 구분합니다. 변경은 다음 검색부터 적용됩니다.

`sources = { "latin" }`에서 `e`는 `é`와 `é`, `o`는 `ø`, `ae`는 `æ`, `ss`는 `ß`를 찾습니다.
대문자는 대문자 코드(`É` → `E`, `Æ` → `AE`)를 가지며 같은 대소문자 설정을 따릅니다.
결합 악센트도 문자와 함께 매칭합니다. [Latin 범위와 출처](docs/latin.md)를 참고하세요.

한글은 로마자가 아닌 키 입력으로 검색합니다(`gksrmf → 한글`). 검색할 때는 영문 입력을 유지하세요.
`rk → 가`와 `Rk → 까`는 `ignorecase` / `smartcase`와 관계없이 구분합니다.
[한글 source](https://github.com/dirichy/flash-any-korean.nvim)를 참고하세요.

### 검색 모드

`search()`는 같은 source로 화면 밖을 포함한 현재 버퍼의 다음 결과를 찾습니다. 순환 검색은 `wrapscan`을 따릅니다.
입력 중 결과를 미리 보고 Enter로 확정하며, Esc는 원래 위치로 돌아가고 Backspace는 입력을 지웁니다.
레이블이 없으며 결과가 하나여도 자동으로 끝나지 않습니다. 매우 긴 줄에서는 잠시 지연될 수 있습니다.

플러그인은 기본 검색 키를 등록하지 않습니다. 위 lazy.nvim 설정은 `<leader>/`를 사용하며 필요에 따라 바꾸거나 삭제할 수 있습니다.
다른 플러그인 관리자에서는 setup 후 다음 매핑을 추가하세요.

```lua
vim.keymap.set("n", "<leader>/", function() require("flash-any").search() end, { desc = "Flash Any search" })
```

예를 들어 병음을 활성화하면 `zhongwen`으로 “中文”을 찾습니다. ASCII 기호는 정규식이 아닌 문자 그대로 처리합니다.
한 번만 뒤로 검색하거나 순환을 끄려면 `search()`에 옵션을 전달하세요.

```lua
require("flash-any").search({ search = { forward = false, wrap = false } })
```

#### 반복 검색과 기본 키

위 lazy.nvim 설정에는 반복 검색 키가 포함되어 있습니다. 다른 플러그인 관리자에서는 setup 후 다음 매핑을 추가하세요.
`gn/gN`은 다음 또는 이전 결과를 선택합니다. 이동만 필요하면 이 두 키는 생략해도 됩니다.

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

Enter로 확정한 뒤 `n`은 이전 방향으로, `N`은 반대 방향으로 검색합니다. Esc로 취소하면 이전 검색어가 유지됩니다.
`2n`, `dn`, `dgn`, `cgn` 후 `.`로 수정 반복 등 횟수와 연산자도 지원합니다.
검색어는 버퍼를 바꿔도 유지되며 반복 검색은 현재 커서에서 시작합니다.

`/`, `?`, `*`, `#` 등의 기본 검색을 쓰면 `n/N/gn/gN`은 기본 검색으로 돌아갑니다.
flash-any 검색 후에는 flash-any 검색어를 반복합니다. 기존 매핑에도 같은 방식으로 합칠 수 있습니다.

<details>
<summary>Neovim 기본 검색 패턴 유지</summary>

기본적으로 검색 확정 시 기본 검색 레지스터 `@/`를 비워 위 매핑이 새 flash-any 검색어를 사용하게 합니다.
기본 검색 패턴을 유지하려면 `clear_search_register = false`로 설정하세요.

```lua
require("flash-any").setup({ sources = { "latin" }, clear_search_register = false })
require("flash-any").search({ clear_search_register = true }) -- 이번 호출만 비우기
-- 또는 setup 기본값을 유지하고 이번만 기본 패턴 보존:
require("flash-any").search({ clear_search_register = false })
```

비우기를 끄면 `@/`가 비어 있지 않을 때 위 매핑은 기본 검색을 우선합니다.
독립 검색 키를 쓰거나 검색 분기를 직접 설정하는 경우에 적합합니다.

flash-any 검색어는 기본 검색 기록에 추가되지 않습니다. `@/`를 비우면 기본 검색 강조도 사라집니다.
`/<Enter>`, `:s//…/`, 검색 개수와 `Ctrl-R /`은 flash-any 검색어를 재사용할 수 없습니다.

</details>

<details>
<summary>항상 n은 앞으로, N은 뒤로 검색</summary>

이전 검색이 `/` 또는 `?`인지와 관계없이 `n`으로 앞으로, `N`으로 뒤로 이동하려면 해당 두 매핑을 다음으로 바꾸세요.
`opts.forward`는 저장된 검색 방향을 바꾸지 않고 절대 방향을 지정합니다.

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

### 문자 이동 f/F/t/T

flash-any setup에 `char = true`를 설정하면 `f/F/t/T`를 모두 활성화합니다.

```lua
require("flash-any").setup({ sources = { "latin", "pinyin" }, char = true })
```

`fz`는 활성화한 source에 따라 “中”(zhong), ζ(zeta), 🦓(zebra)와 문자 z로 이동합니다.
횟수, `;`/`,` 반복과 연산자는 Flash와 같은 방식으로 씁니다.
Flash 설정이 있다면 Flash를 먼저, flash-any를 나중에 설정하세요. `multi_line`, `jump_labels`와 사용자 키는 유지됩니다.
`modes.char.enabled = false`는 문자 이동을 비활성화합니다.
직접 연결하려면 `require("flash-any").char`를 사용할 수 있습니다. [개발 설명](docs/development.md)을 참고하세요.
lazy.nvim에서는 `lazy = false`로 시작 시 로드하거나, 위 예처럼 `keys`에 일반·비주얼·연산자 대기 모드의
`f/F/t/T`를 등록해 키 입력 시 로드할 수 있습니다.

## 사전 설정

setup의 `sources`에 source 이름을 추가합니다. 전용 옵션은 `name`을 가진 테이블로 설정하세요.
예를 들어 Flypy 솽핀과 Emoji 이름의 접두 매칭을 활성화하려면 다음처럼 설정합니다.

```lua
require("flash-any").setup({
  sources = {
    "latin",
    { name = "pinyin", scheme = "flypy", fuzzy = true },
    { name = "emoji", matcher = "prefix" },
  },
})
```

외부 source 플러그인은 setup 전에 로드하세요. 솽핀, 유사 발음 등의 전용 옵션은 각 source 문서를 참고하세요.

`matcher`는 `full_code`(전체 코드), `initial`(전체 코드 또는 첫 글자), `prefix`(코드 접두사),
`letter`(대소문자 설정을 따르는 전체 코드)를 지원합니다. 보통 source의 기본값을 유지하면 됩니다.
`fallback = true`는 앞선 source에 없는 문자에만 코드를 추가합니다.

### 사전 업데이트

source 설치나 업데이트 후에는 Neovim을 다시 시작하세요. 사전을 직접 수정했다면 다음으로 다시 빌드합니다.

```lua
require("flash-any").rebuild()
```

빌드 중에도 기존 사전을 사용할 수 있습니다. 첫 빌드가 끝나기 전에는 문자 그대로의 매칭만 지원합니다.
빌드 실패 시 `:checkhealth flash-any`로 설정과 의존성을 점검하고 수정한 뒤 `rebuild()`를 호출하세요.

미리 빌드한 사전은 setup에 `binary = "/path/flash-any.bin"`을 설정해 불러올 수 있습니다.
내보내기와 버전 요구 사항은 [사전 참고 문서](docs/sources.md)를 참고하세요.

### 사용자 사전

소량의 사용자 문자나 기호는 `data`, 큰 사전은 `file`을 사용하세요.

```lua
sources = {
  { data = { ["👩‍💻"] = { "dev", "coder" }, ["á"] = "accent", ["中国"] = "zhongguo" }, matcher = "prefix" },
  {
    file = "/path/table.dict.yaml",
    matcher = "full_code",
    -- 필요하면 코드 변환
    -- converter = "/path/converter.lua",
  },
}
```

`data`의 키는 문자, 완전한 Emoji 또는 구절이며 값은 코드 문자열이나 코드 배열입니다.
일반 코드는 NUL을 포함하지 않는 비어 있지 않은 ASCII 문자열입니다.

`file`은 Rime, TSV, CSV, 공백 구분, Fcitx와 IBus 사전을 지원합니다. TSV는 한 줄에 문자와 코드를 Tab으로 구분합니다.
같은 문자에 여러 코드가 있으면 줄을 나눠 적으세요. 변환이 필요하면 `converter`를 설정합니다. [사전 참고 문서](docs/sources.md)를 참고하세요.

source 플러그인을 만들려면 [단계별 가이드](docs/writing-sources.md)부터 시작하세요.
[데모 녹화 설명](demos/README.md)에는 녹화 방법과 README 템플릿이 있습니다.

## 모든 문자 검색

희귀 한자부터 수학 기호와 Emoji까지 각자의 코드로 검색하며 백만 항목 규모의 사전도 지원합니다.
다른 문자나 입력 방식이 필요하면 [자신만의 source 플러그인](docs/writing-sources.md)을 만들 수 있습니다.

![모든 문자 검색](https://github.com/dirichy/flash-any.nvim/releases/download/demos/mixed-any.gif)

[전체 source 데모 보기 (MP4)](https://github.com/dirichy/flash-any.nvim/releases/download/demos/mixed-any.mp4)

## 개발과 측정

[구현과 빌드](docs/development.md) · [사전 참고 문서](docs/sources.md) ·
[성능 비교](docs/comparisons.md) · [데모 녹화](demos/README.md).

## 라이선스

코드는 [MIT](LICENSE)입니다. Unicode 데이터는 원래 라이선스를 따릅니다. [THIRD_PARTY.md](THIRD_PARTY.md)를 참고하세요.
각 외부 source는 사전 출처와 라이선스를 제공합니다.
