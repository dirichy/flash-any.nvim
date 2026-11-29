-- Isolated real jumps; instrumentation observes Flash update work, not video FPS.
local root = vim.fn.getcwd()
dofile(root .. "/scripts/source_path.lua")
vim.opt.runtimepath:prepend(root)
vim.opt.runtimepath:prepend(vim.env.FLASH_NVIM_PATH or (root .. "/.dev/flash.nvim"))
vim.opt.runtimepath:prepend(vim.env.FLASH_ZH_PATH or (root .. "/.dev/flash-zh.nvim"))
vim.opt.runtimepath:prepend(vim.env.TOKYONIGHT_PATH or (root .. "/.dev/tokyonight.nvim"))
local config = dofile(root .. "/demos/compare.lua")
if config.scene == "mixed" then
	config = vim.json.decode(table.concat(vim.fn.readfile(root .. "/demos/output/mixed-any-config.json"), "\n"))
end
local name = config.scene .. "-" .. config.provider
vim.opt.swapfile = false
vim.opt.shadafile = "NONE"
vim.opt.termguicolors = true
vim.opt.number = false
vim.opt.signcolumn = "no"
vim.opt.wrap = false
vim.opt.laststatus = 3
vim.opt.showmode = false
vim.opt.ruler = false
vim.opt.shortmess:append("I")
vim.cmd.colorscheme("tokyonight-night")
vim.opt.winbar = "  "
	.. ({ any = "flash-any.nvim", flash = "flash.nvim", zh = "flash-zh.nvim" })[config.provider]
	.. " / "
	.. config.title
vim.opt.statusline = "  s: search  |  Enter: jump%=%{get(g:, 'compare_keys', '')}  "
require("flash").setup({ modes = { char = { enabled = false }, search = { enabled = false } } })
local plugin = require(({ any = "flash-any", flash = "flash", zh = "flash-zh" })[config.provider])
if config.provider == "any" then
	plugin.setup({ binary = config.binary })
end
local original = config.lines
vim.api.nvim_buf_set_lines(0, 0, -1, false, original)
vim.bo.modified = false
local demo = { updates = {}, jumps = {}, config = config }
-- Recording-only dependency on Flash.State.update, pinned with Flash's revision.
local State = require("flash.state")
local update = State.update
function State:update(opts)
	local start = vim.uv.hrtime()
	local ret = update(self, opts)
	demo.state = self
	local elapsed = (vim.uv.hrtime() - start) / 1e6
	if opts and opts.pattern and opts.pattern ~= "" then
		demo.updates[#demo.updates + 1] = { pattern = self.pattern(), ms = elapsed, matches = #self.results }
	end
	return ret
end
vim.on_key(function(_, typed)
	if typed and typed ~= "" then
		vim.g.compare_keys = ((vim.g.compare_keys or "") .. vim.fn.keytrans(typed)):sub(-40)
		vim.schedule(function()
			vim.cmd.redrawstatus()
		end)
	end
end, vim.api.nvim_create_namespace("compare-keys"))
function demo.jump()
	vim.api.nvim_win_set_cursor(0, { 1, 0 })
	vim.g.compare_keys = "s "
	plugin.jump({ search = { multi_window = false }, jump = { autojump = false } })
	local state = assert(demo.state)
	demo.jumps[#demo.jumps + 1] =
		{ pattern = state.pattern(), cursor = vim.api.nvim_win_get_cursor(0), matches = #state.results }
end
vim.keymap.set("n", "s", demo.jump)
function demo.verify(report_name)
	local ok, err = pcall(function()
		local expected = config.scene == "mixed" and #config.queries or 1
		assert(#demo.jumps == expected, "missing jumps")
		for i, jump in ipairs(demo.jumps) do
			local query = config.scene == "mixed" and config.queries[i] or config.queries[#config.queries]
			assert(jump.pattern == query and jump.matches > 0, "query failed: " .. query)
			local row = config.scene == "long" and 4 or 1
			local col = config.scene == "ascii" and assert(original[1]:find("sample", 1, true)) - 1 or 0
			assert(
				vim.deep_equal(jump.cursor, config.targets and config.targets[i] or { row, col }),
				"unexpected jump: " .. vim.inspect(jump)
			)
		end
		local seen = {}
		for _, item in ipairs(demo.updates) do
			if item.matches > 0 then
				seen[item.pattern] = true
			end
		end
		for _, query in ipairs(config.queries) do
			assert(seen[query], "missing intermediate query: " .. query)
		end
		assert(vim.deep_equal(vim.api.nvim_buf_get_lines(0, 0, -1, false), original), "fixture changed")
		assert(not vim.bo.modified and vim.v.errmsg == "", vim.v.errmsg)
	end)
	vim.fn.writefile({
		vim.json.encode({
			verified = ok,
			error = not ok and tostring(err) or nil,
			updates = demo.updates,
			jumps = demo.jumps,
			config = config,
			timing = "Flash.State.update wall ms; excludes terminal presentation and input queue",
		}),
	}, root .. "/demos/output/" .. (report_name or name .. "-verification.json"))
	assert(ok, err)
end
_G.CompareDemo = demo
