#!/usr/bin/env -S nvim -l

vim.opt.runtimepath:prepend(vim.uv.cwd())
local registry = require("flash-any.source")
local tables = require("flash-any.table")
local root = vim.fn.tempname()
vim.fn.mkdir(root .. "/lua/flash-any/sources", "p")
local function write(name, lines)
	vim.fn.writefile(lines, root .. "/lua/flash-any/sources/" .. name .. ".lua")
end
write("algorithm", {
	'error("discovery must not execute a source module")',
})
vim.opt.runtimepath:append(root)
assert(vim.tbl_contains(registry.available(), "algorithm"))
assert(package.loaded["flash-any.sources.algorithm"] == nil)
print("ok - runtime discovery does not execute source modules")

local factories = require("flash-any.factory")
write("versioned", {
	"_G.source_module_runs = (_G.source_module_runs or 0) + 1",
	"return {version = 'release-1', build = function() error('version checks must not call build') end}",
})
local declaration = require("flash-any.sources.versioned")
assert(type(declaration.build) == "function" and declaration.version == "release-1")
assert(factories.load("versioned") == declaration)
assert(factories.load("versioned") == declaration and rawget(_G, "source_module_runs") == 1)
for index, invalid in ipairs({ "false", "{}", "''", "0/0", "math.huge" }) do
	local name = "invalid_version_" .. index
	write(name, { "return {build = function() return {} end, version = " .. invalid .. "}" })
	assert(not pcall(factories.load, name), "invalid source versions must fail")
end

-- Build a private external plugin fixture instead of shipping example sources.
vim.fn.mkdir(root .. "/lua/flash-any/tables", "p")
vim.fn.writefile({ 'return { codes = { ["あ"] = { "a" } } }' }, root .. "/lua/flash-any/tables/japan.lua")
vim.fn.writefile({ "あ\ta", "い\ti" }, root .. "/lua/flash-any/tables/japan.tsv")
write("japan", {
	'return {build = function() return { codetable = "japan", matcher = "full_code" } end}',
})
assert(vim.tbl_contains(registry.available(), "japan"))
assert(package.loaded["flash-any.tables.japan"] == nil)
local definition = require("flash-any.sources.japan").build({})
assert(definition.codetable == "japan" and definition.data == nil)
assert(package.loaded["flash-any.tables.japan"] == nil)
local source = registry.load("japan")
assert(source == registry.load("japan"))
assert(source.data["い"][1] == "i")
local padded = registry.load("japan", { append_space_below = 2 })
assert(padded ~= source and padded.data["あ"][1] == "a ")
assert(padded.data["い"][1] == "i " and source.data["い"][1] == "i")
local converted = tables.load("japan", {
	convert = function(codes)
		return vim.tbl_map(string.upper, codes)
	end,
	extra = { ["あ"] = "extra" },
})
assert(converted["あ"][1] == "extra" and converted["い"][1] == "I")
local extended = tables.load("japan", { extra = { a = "ascii" } })
assert(extended.a[1] == "ascii" and source.data.a == nil)
assert(source.data["あ"][1] == "a" and source.data["い"][1] == "i")
local clustered = tables.load("japan", { extra = { ["á"] = "accent", ["👩‍💻"] = "dev" } })
assert(clustered["á"][1] == "accent" and clustered["👩‍💻"][1] == "dev")
assert(source.data["á"] == nil and source.data["👩‍💻"] == nil)
print("ok - external tables support conversion and private overrides")

write("romaji", { 'return {build = function() return { codetable = "japan" } end}' })
local romaji = registry.load("romaji")
assert(romaji.data ~= source.data and romaji.data["い"][1] == "i")
assert(require("flash-any.tables.japan").codes["あ"][1] == "a")
print("ok - a source can declare a differently named table with its own cache")

assert(package.loaded["flash-any.build"] == nil, "source/table loading must not depend on the builder")

local native = require("flash-any.native")
local function run(text, pattern, specs)
	local path = root .. "/test.bin"
	require("flash-any.build").binary({ sources = specs, output = path })
	vim.api.nvim_buf_set_lines(0, 0, -1, false, { text })
	return native.get(0, {
		pattern = function()
			return pattern
		end,
	}, { from = { 1, 0 }, to = { 1, 0 } }, native.load(path))
end
assert(#run("あい", "ai", { "japan" }) == 1)
assert(#run("あい", "word", { "japan" }) == 0)
assert(#run("あい", "word", { { name = "japan", data = { ["あ"] = "a" } } }) == 0)
assert(#run("あい", "ai", { { name = "japan", matcher = "prefix" } }) == 1)
assert(#run("あ", "x", { { name = "japan", data = { ["あ"] = "x" } } }) == 1)
assert(#run("a", "x", { { name = "japan", data = { a = "x" } } }) == 1)
---@type any Deliberately invalid public input.
local invalid = { name = "japan", matcher = function() end }
assert(not pcall(registry.resolve, { invalid }))
assert(#run("あ", "x ", { { name = "japan", groups = { a = { "x" } }, append_space_below = 2 } }) == 1)
assert(#run("あ", "A", { { name = "japan", groups = { a = { "A" } } } }) == 1)
assert(source.groups == nil, "configured groups must not alter the default source")
print("ok - an installed source is usable by name with matcher/data overrides")

write(
	"algorithm",
	{ 'return {build = function(opts) return { data = { ["あ"] = { opts.key or "x" } }, fallback = true } end}' }
)
assert(#run("あ", "z", { { name = "algorithm", key = "z" } }) == 1)
assert(#run("あ", "z", { { data = { ["あ"] = "a" } }, { name = "algorithm", key = "z" } }) == 0)
assert(#run("あ", "z", { { data = { ["あ"] = "a" } }, { name = "algorithm", key = "z", fallback = false } }) == 1)
-- Algorithmic sources may return prepared dictionaries with string-valued codes.
write("prepared", { "return {build = function() return { prepared = true, data = { ['あ'] = 'x' } } end}" })
assert(#run("あ", "x", { "prepared" }) == 1)
write("invalid_factory", { "return {}" })
write("old_factory", { "return function(opts) return {data = {['あ'] = opts.key or 'x'}} end" })
local old_factory = require("flash-any.sources.old_factory")
assert(factories.load("old_factory").build == old_factory)
assert(factories.load("old_factory").version == nil)
assert(require("flash-any.sources.old_factory") == old_factory, "require must keep returning the original function")
assert(#run("あ", "x", { "old_factory" }) == 1)
assert(#run("あ", "z", { { name = "old_factory", key = "z" } }) == 1)
write("invalid_build", { "return {build = true}" })
write("invalid_result", { "return {build = function() return false end}" })
write("invalid_codetable", { "return {build = function() return { codetable = {} } end}" })
write("conflicting_data", { 'return {build = function() return { codetable = "japan", data = {} } end}' })
write("missing_table", { 'return {build = function() return { codetable = "missing" } end}' })
write("broken", { 'error("source initialization failed")' })
assert(not pcall(registry.load, "missing"))
assert(not pcall(registry.load, "invalid_factory"))
assert(not pcall(registry.load, "invalid_build"))
assert(not pcall(registry.load, "invalid_result"))
for _, name in ipairs({ "invalid_codetable", "conflicting_data", "missing_table" }) do
	assert(not pcall(registry.load, name))
end
local ok, err = pcall(registry.load, "broken")
assert(not ok and tostring(err):find("source initialization failed", 1, true))
print("ok - invalid and broken source factories report their errors")

vim.fn.delete(root, "rf")
print("all source extension tests passed")
