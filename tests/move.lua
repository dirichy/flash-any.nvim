vim.opt.rtp:prepend(vim.uv.cwd())
local target, jump
package.loaded.flash = {
	jump = function(opts)
		assert(opts.after == nil and opts.jump.autojump == false)
		assert(opts.labels == "abc", "preserve configured Flash options")
		if jump then
			return jump(opts)
		end
		if target then
			opts.action({
				win = target.win or vim.api.nvim_get_current_win(),
				pos = target.pos,
				end_pos = target.finish or target.pos,
			})
		end
	end,
}
local plugin = require("flash-any")
plugin.setup({ sources = {}, labels = "abc" })
assert(not pcall(plugin.move, { after = "yes" }))
local function normal(s)
	vim.cmd.normal({ args = { vim.keycode(s) }, bang = true })
end
local count = 0
local function case(name, lines, start, selection, dest, expected, after, option)
	normal("<Esc>")
	vim.cmd.enew({ bang = true })
	vim.o.selection = option or "inclusive"
	vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
	vim.cmd("let &undolevels = &undolevels")
	vim.api.nvim_win_set_cursor(0, start)
	vim.fn.setreg("z", "keep-z")
	vim.fn.setreg("a", "keep-unnamed")
	vim.fn.setreg('"', { points_to = "a" })
	normal(selection)
	target = dest
	plugin.move({ after = after })
	assert(
		vim.deep_equal(vim.api.nvim_buf_get_lines(0, 0, -1, false), expected),
		name .. ": " .. vim.inspect(vim.api.nvim_buf_get_lines(0, 0, -1, false))
	)
	assert(vim.fn.getreg("z") == "keep-z" and vim.fn.getreg('"') == "keep-unnamed", name .. ": registers")
	if name == "cancel" or name == "inside" then
		assert(vim.fn.mode() == "v", name .. ": preserve selection")
	else
		assert(vim.fn.mode() == "n", name .. ": finish in Normal")
		vim.cmd.undo()
		assert(vim.deep_equal(vim.api.nvim_buf_get_lines(0, 0, -1, false), lines), name .. ": one undo")
	end
	count = count + 1
end
case("before", { "ABC DEF xyz" }, { 1, 0 }, "v2l", { pos = { 1, 8 } }, { " DEF ABCxyz" })
case("after", { "ABC DEF xyz" }, { 1, 0 }, "v2l", { pos = { 1, 8 }, finish = { 1, 10 } }, { " DEF xyzABC" }, true)
case(
	"backward after",
	{ "abc DEF XYZ" },
	{ 1, 8 },
	"v2l",
	{ pos = { 1, 0 }, finish = { 1, 2 } },
	{ "abcXYZ DEF " },
	true
)
case("cancel", { "abc DEF xyz" }, { 1, 0 }, "v2l", nil, { "abc DEF xyz" })
case("inside", { "abc DEF xyz" }, { 1, 0 }, "v2l", { pos = { 1, 1 } }, { "abc DEF xyz" })
case("above", { "one", "two", "three", "four" }, { 1, 0 }, "Vj", { pos = { 4, 1 } }, { "three", "one", "two", "four" })
case(
	"below",
	{ "one", "two", "three", "four" },
	{ 1, 0 },
	"Vj",
	{ pos = { 4, 1 } },
	{ "three", "four", "one", "two" },
	true
)
case(
	"block",
	{ "abc DEF", "ghi JKL", "mno PQR" },
	{ 1, 0 },
	"<C-v>jl",
	{ pos = { 2, 4 } },
	{ "c DEF", "i abJKL", "mngho PQR" }
)
case(
	"block after",
	{ "abc DEF", "ghi JKL", "mno PQR" },
	{ 1, 0 },
	"<C-v>jl",
	{ pos = { 2, 4 } },
	{ "c DEF", "i JabKL", "mnogh PQR" },
	true
)
case("exclusive", { "abc DEF xyz" }, { 1, 0 }, "v3l", { pos = { 1, 8 } }, { " DEF abcxyz" }, false, "exclusive")
case(
	"unicode after",
	{ "你好 abc 世界" },
	{ 1, 0 },
	"vl",
	{ pos = { 1, 11 }, finish = { 1, 14 } },
	{ " abc 世界你好" },
	true
)
normal("<Esc>")
vim.o.selection = "inclusive"
vim.cmd.enew({ bang = true })
vim.api.nvim_buf_set_lines(0, 0, -1, false, { "ABC def" })
local src = vim.api.nvim_get_current_buf()
local sw = vim.api.nvim_get_current_win()
vim.cmd.vnew()
local dw = vim.api.nvim_get_current_win()
local db = vim.api.nvim_get_current_buf()
vim.api.nvim_buf_set_lines(db, 0, -1, false, { "TARGET" })
vim.api.nvim_set_current_win(sw)
vim.api.nvim_win_set_cursor(0, { 1, 0 })
normal("v2l")
target = { win = dw, pos = { 1, 0 }, finish = { 1, 5 } }
plugin.move({ after = true })
assert(vim.deep_equal(vim.api.nvim_buf_get_lines(src, 0, -1, false), { " def" }))
assert(vim.deep_equal(vim.api.nvim_buf_get_lines(db, 0, -1, false), { "TARGETABC" }))
assert(vim.fn.mode() == "n" and vim.api.nvim_get_current_win() == dw)
print("passed " .. count .. " before/after, selection, register and undo cases; cross-buffer move passed")

-- Exercise the real Flash loop and matcher through the public entry point.
vim.opt.runtimepath:prepend(vim.env.FLASH_NVIM_PATH or vim.uv.cwd() .. "/.dev/flash.nvim")
package.loaded.flash = nil
local flash = require("flash")
flash.setup({ modes = { char = { enabled = false }, search = { enabled = false } } })
jump = flash.jump
vim.api.nvim_buf_set_lines(0, 0, -1, false, { "XYZ def 你好" })
vim.api.nvim_win_set_cursor(0, { 1, 0 })
normal("v2l")
vim.api.nvim_feedkeys(vim.keycode("<CR>"), "t", false)
plugin.move({ after = true, pattern = "你好", search = { multi_window = false } })
assert(vim.api.nvim_get_current_line() == " def 你好XYZ", vim.api.nvim_get_current_line())
assert(vim.fn.mode() == "n")
print("real Flash matcher and after-match placement passed")
