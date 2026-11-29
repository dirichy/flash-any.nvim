vim.opt.runtimepath:prepend(vim.uv.cwd())
local root = vim.fn.tempname()
vim.fn.mkdir(root, "p")
local file = root .. "/tiger.dict.yaml"
vim.fn.writefile({
	"name: test",
	"columns: [text, code, weight]",
	"...",
	"甲\tab\t100",
	"乙\tab\t80",
	"丙\tab\t50",
	"丁\tab\t30",
	"戊\tab\t10",
	"己\tcd\t100",
	"庚\tcd\t80",
	"辛\tef\t0",
	"壬\tef\t0",
	"癸\tef\t0",
	"中国\tword\t200",
	"子\tzz;\t10",
	"丑\txy,z\t10",
	"赤\tgch\t100",
	"羔\tgch\t80",
	"，\t,",
	"。\t.\t",
	"无\tuv",
	"零\tuv\t0",
}, file)
local resolved = require("flash-any.source").resolve({ { file = file, selection = { keys = { " ", ";" } } } })[2]
assert(vim.deep_equal(resolved.data["甲"], { "ab" }), "base code must be stored only once")
assert(resolved.selectors["甲"].ab == " " and resolved.selectors["乙"].ab == ";")
assert(resolved.selectors["丙"] == nil)
assert(package.loaded["flash-any.build"] == nil, "weighted source resolution must not load the builder")
local build, native = require("flash-any.build"), require("flash-any.native")
local serial = 0
local function engine(opts)
	serial = serial + 1
	local spec = vim.tbl_extend("force", { file = file, selection = { keys = { " ", ";" } } }, opts or {})
	local output = root .. "/" .. serial .. ".bin"
	build.binary({ sources = { spec, { data = { ["，"] = ",", ["。"] = "." } } }, output = output })
	return native.load(output), output
end
local function scan(book, text, query)
	return book:new_state():scan(0, 0, 1, 1, 1, { text }, query, { "a", " ", ";", "'", ",", "." })
end
local function found(book, text, query)
	return #scan(book, text, query) > 0
end
local book = engine()
assert(found(book, "中国", "word") and found(book, "中国", "word "))
for _, text in ipairs({ "甲", "乙", "丙", "丁", "戊" }) do
	assert(found(book, text, "ab"))
	assert(found(book, text .. "己", "abcd"), "bare codes must continue without selectors")
	assert(found(book, text .. "，己", "ab,cd"), "punctuation is an ordinary following glyph")
end
for rank, key in ipairs({ " ", ";" }) do
	for index, text in ipairs({ "甲", "乙", "丙", "丁", "戊" }) do
		assert(found(book, text, "ab" .. key) == (index == rank), "unconsumed selectors naturally fail")
		assert(found(book, text .. key, "ab" .. key), "following literal text may consume any selector")
	end
end
assert(not found(book, "丙", "ab'"), "third-choice key must not be enabled by default")
assert(found(book, "丙'", "ab'"))
assert(found(book, "羔", "gch;") and not found(book, "赤", "gch;"))
assert(found(book, "赤;", "gch;") and found(book, "羔;", "gch;;"))
assert(found(book, "赤羔", "gchgch;") and found(book, "赤羔", "gch gch;"))
assert(found(book, "甲 己", "ab cd"), "both consuming and omitting the suffix must remain possible")
assert(found(book, "乙己", "ab;cd") and not found(book, "甲己", "ab;cd"))
assert(found(book, "庚", "cd;") and not found(book, "己", "cd;"))
assert(found(book, "壬", "ef;"), "weight ties must preserve input order")
local first_next, second_next = scan(book, "甲", "ab")[1].next, scan(book, "乙", "ab")[1].next
assert(first_next[" "] and second_next[";"])
local labels = book:new_state():scan(0, 0, 1, 1, 1, { "甲乙丙" }, "ab", { " ", ";", "a", "b", "c" })
assert(#labels == 3)
for _, result in ipairs(labels) do
	assert(result.label ~= " " and result.label ~= ";", "valid next keys cannot become labels")
end
local custom = engine({ selection = { keys = { "=", ":", "?" } } })
assert(found(custom, "甲", "ab=") and found(custom, "乙", "ab:") and found(custom, "丙", "ab?"))
assert(not found(custom, "乙", "ab;"))
local four = engine({ selection = { keys = { " ", ";", "'", ":" } } })
assert(found(four, "丙", "ab'") and found(four, "丁", "ab:") and not found(four, "戊", "ab:"))
local disabled = engine({ selection = false })
assert(found(disabled, "甲己", "abcd") and not found(disabled, "乙", "ab;"))
assert(found(disabled, "甲;", "ab;"))
for _, opts in ipairs({
	{ selection = { keys = {} } },
	{ selection = { keys = { "a", "a" } } },
	{ selection = { keys = { "中" } } },
	{ selection = { keys = false } },
	{ selection = {}, append_space_below = 4 },
	{ selection = {}, matcher = "initial" },
}) do
	assert(not pcall(engine, opts))
end
local multiple = engine({ selection = { keys = { "one", "two" } } })
assert(found(multiple, "甲", "abone") and found(multiple, "乙", "abtwo"))
assert(found(book, "子", "zz;") and found(book, "子", "zz; "))
assert(found(book, "丑,", "xy,z,"), "literal code punctuation must remain intact")
-- Missing/empty weights keep bare codes without taking any selector rank.
local unweighted = require("flash-any.source").resolve({ { file = file, selection = { keys = { " ", ";" } } } })[2]
assert(not unweighted.selectors["，"] and not unweighted.selectors["。"])
assert(not unweighted.selectors["无"] and unweighted.selectors["零"].uv == " ")
local rows, ranks = build.read(file, { weights = true })
assert(ranks)
assert(rows["，"] and not ranks[","] and not ranks["."])
assert(not ranks.uv["无"] and ranks.uv["零"].weight == 0)
-- Weighted input has no legacy fourth order column.
local legacy = root .. "/four-columns.tsv"
vim.fn.writefile({ "甲\tab\t100\t1" }, legacy)
assert(not pcall(build.read, legacy, { weights = true }))
assert(not pcall(build.read, legacy, { columns = { "text", "code", "weight", "order" } }))
-- A source factory only declares its weighted file and default keys.
package.preload["flash-any.sources.weighted_fixture"] = function()
	return {
		build = function()
			return { file = file, selection = { keys = { " ", ";" } } }
		end,
	}
end
local function named(opts)
	local spec = vim.tbl_extend("force", { name = "weighted_fixture" }, opts or {})
	local output = root .. "/named.bin"
	build.binary({ sources = { spec }, output = output })
	return native.load(output)
end
assert(found(named(), "甲", "ab ") and found(named(), "乙", "ab;"))
assert(found(named({ selection = {} }), "乙", "ab;"))
assert(not found(named({ selection = false }), "乙", "ab;"))
assert(found(named({ selection = { keys = { "=", ":" } } }), "乙", "ab:"))
local override = root .. "/override.tsv"
vim.fn.writefile({ "乙\tab\t100", "甲\tab\t80" }, override)
assert(found(named({ file = override }), "乙", "ab "))
assert(found(named({ data = { ["甲"] = "x" }, selection = false }), "甲", "x"))
assert(not pcall(named, { data = { ["甲"] = "x" } }), "inline overrides cannot silently invent ranks")
assert(not pcall(named, { matcher = "initial" }))
-- Default descriptors remain reusable after overrides and disabled selection.
assert(found(named(), "乙", "ab;"))
-- The C suffix matcher also handles partial multi-byte ASCII suffixes without expanding aliases.
local valid = root .. "/metadata.bin"
local parameters = ";!"
native.write(valid, { ";", "甲" }, {
	{ { native.modes.literal, ";" } },
	{ { native.modes.suffix, "ab", parameters } },
})
local suffix = native.load(valid)
assert(found(suffix, "甲", "ab") and found(suffix, "甲", "ab;!"))
assert(scan(suffix, "甲", "ab;")[1].next["!"])
assert(not found(suffix, "甲", "ab;?") and found(suffix, "甲;", "ab;!;"))
local handle = assert(io.open(valid, "rb"))
local bytes = handle:read("*a")
handle:close()
local payload = string.char(128 + native.modes.suffix, #parameters) .. parameters .. "ab"
local at = assert(bytes:find(payload, 1, true))
for _, edit in ipairs({ { at + 1, 0 }, { at + 1, 127 }, { at + 2, 255 }, { at, 160 }, { at, 192 }, { 8, 6 } }) do
	local index, replacement = unpack(edit)
	local corrupted = bytes:sub(1, index - 1) .. string.char(replacement) .. bytes:sub(index + 1)
	local output = assert(io.open(root .. "/bad.bin", "wb"))
	output:write(corrupted)
	output:close()
	assert(not pcall(native.load, root .. "/bad.bin"))
end
assert(not pcall(native.write, root .. "/empty.bin", { "甲" }, { { { native.modes.suffix, "ab", "" } } }))
vim.fn.delete(root, "rf")
print("generic ranked selection and optional suffix tests passed")
