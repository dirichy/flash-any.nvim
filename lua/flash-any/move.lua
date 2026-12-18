local M = {}
local ns = vim.api.nvim_create_namespace("flash_any_move")

---@param opts table Flash options resolved by setup.
---@param after boolean
function M.move(opts, after)
	local mode = vim.fn.mode()
	if mode ~= "v" and mode ~= "V" and mode ~= "\22" then
		return
	end
	local source_win = vim.api.nvim_get_current_win()
	local source = vim.api.nvim_get_current_buf()
	local cursor = vim.api.nvim_win_get_cursor(0)
	local regions = vim.fn.getregionpos(vim.fn.getpos("v"), vim.fn.getpos("."), {
		type = mode,
		exclusive = vim.o.selection == "exclusive",
	})
	-- Native yank preserves block width, virtual columns and selection=exclusive.
	local saved = { z = vim.fn.getreginfo("z"), unnamed = vim.fn.getreginfo('"') }
	vim.cmd.normal({ args = { '"zy' }, bang = true })
	local text, regtype = vim.fn.getreg("z", 1, true), vim.fn.getregtype("z")
	vim.fn.setreg("z", saved.z)
	vim.fn.setreg('"', saved.unnamed)
	local tick = vim.api.nvim_buf_get_changedtick(source)
	local target
	local ok, err = pcall(function()
		require("flash").jump(vim.tbl_deep_extend("force", opts, {
			search = { multi_window = true },
			jump = { autojump = false },
			action = function(match)
				local pos = after and match.end_pos or match.pos
				target = { win = match.win, pos = { pos[1], pos[2] } }
			end,
		}))
	end)
	if not vim.api.nvim_win_is_valid(source_win) or not vim.api.nvim_buf_is_valid(source) then
		return
	end
	vim.api.nvim_set_current_win(source_win)
	vim.api.nvim_win_set_cursor(0, cursor)
	vim.cmd.normal({ args = { "gv" }, bang = true })
	if not ok then
		vim.notify(tostring(err), vim.log.levels.ERROR)
		return
	end
	if not target or not vim.api.nvim_win_is_valid(target.win) then
		return
	end
	local dest = vim.api.nvim_win_get_buf(target.win)
	if
		vim.api.nvim_buf_get_changedtick(source) ~= tick
		or not vim.bo[source].modifiable
		or not vim.bo[dest].modifiable
	then
		vim.notify("Cannot move selection: buffer changed or is not modifiable", vim.log.levels.WARN)
		return
	end
	if dest == source then
		for _, region in ipairs(regions) do
			local first, last = region[1], region[2]
			if
				target.pos[1] == first[2]
				and target.pos[2] + 1 >= first[3]
				and (mode == "V" or target.pos[2] + 1 <= last[3])
			then
				return
			end
		end
	end
	-- Track the landing point through deletion, including moves later in the buffer.
	local col = mode == "V" and 0 or target.pos[2]
	local mark = vim.api.nvim_buf_set_extmark(dest, ns, target.pos[1] - 1, col, { right_gravity = false })
	vim.cmd.normal({ args = { '"_d' }, bang = true })
	local pos = vim.api.nvim_buf_get_extmark_by_id(dest, ns, mark, {})
	vim.api.nvim_buf_del_extmark(dest, ns, mark)
	vim.api.nvim_set_current_win(target.win)
	vim.api.nvim_win_set_cursor(0, { pos[1] + 1, pos[2] })
	if dest == source then
		vim.cmd.undojoin()
	end
	vim.api.nvim_put(text, regtype, after, false)
end

return M
