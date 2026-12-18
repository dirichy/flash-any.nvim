local root = vim.fn.tempname()
local start = root .. "/pack/test/start"
vim.fn.mkdir(start, "p")
assert(vim.uv.fs_symlink(assert(vim.uv.cwd()), start .. "/flash-any", { junction = true }))
vim.opt.packpath:prepend(root)

local source, output = root .. "/input.tsv", root .. "/out.lua"
vim.fn.writefile({ "中\tz" }, source)
local err, result
require("flash-any.build").async("table", { source = source, lua = output, format = "tsv" }, function(e, counts)
	err, result = e, counts
end)
assert(vim.wait(10000, function()
	return err ~= nil or result ~= nil
end), "dictionary worker timed out")
assert(not err, err)
assert(vim.deep_equal(result, { 1, 1, 0 }))
assert(vim.deep_equal(dofile(output).codes, { ["中"] = { "z" } }))
print("ok - dictionary worker finds start packages on the parent's packpath")
