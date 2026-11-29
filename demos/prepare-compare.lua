local root = vim.fn.getcwd()
vim.opt.runtimepath:prepend(root)
dofile(root .. "/scripts/source_path.lua")
local config = dofile(root .. "/demos/compare.lua")
vim.fn.mkdir(root .. "/demos/output", "p")
if config.provider == "any" then
	require("flash-any.build").binary({ sources = config.sources, output = config.binary })
end
local fonts = dofile(root .. "/demos/fonts.lua")
if config.scene == "mixed" then
	local sources = require("flash-any.source").resolve(config.sources)
	local tables = require("flash-any.table")
	local engine = require("flash-any.native").load(config.binary)
	local pools = {}
	for _, source in ipairs(sources) do
		if source.data then
			local pool = {}
			for text, codes in pairs(source.data) do
				local scalar = vim.fn.str2list(text)
				if
					#scalar == 1
					and scalar[1] > 127
					and vim.fn.strdisplaywidth(text) > 0
					and (source.name ~= "pinyin" or scalar[1] < 0x4E00 or scalar[1] >= 0x9F00)
				then
					for _, raw in ipairs(codes) do
						local sequence = tables.group_sequence(raw, source.groups)
						local code = raw
						if sequence then
							local parts = {}
							for _, group in ipairs(sequence) do
								parts[#parts + 1] = source.groups[group][1]
							end
							code = table.concat(parts)
						end
						if #code <= 8 and code:match("^[a-z]+$") then
							pool[#pool + 1] = { text = text, code = code, source = source.name }
							break
						end
					end
				end
			end
			table.sort(pool, function(a, b)
				return a.text < b.text
			end)
			assert(#pool > 0, "no mixed demo entries for " .. source.name)
			pools[#pools + 1] = pool
		end
	end
	config.samples, config.targets, config.queries = {}, {}, {}
	local random = 20261129
	local chosen = {}
	for row = 1, 15 do
		local cells = {}
		for col = 1, 38 do
			local pool = pools[(row + col - 2) % #pools + 1]
			local sample, font
			for _ = 1, #pool * 2 do
				random = random * 16807 % 2147483647
				sample = pool[random % #pool + 1]
				font = fonts.find(sample.text)
				if font then
					break
				end
			end
			assert(font, "no font-covered mixed sample")
			local matches = engine:scan(0, 0, #config.samples + 1, 1, 1, { sample.text }, sample.code, nil)
			assert(matches[1] and matches[1].pos[2] == 0, "unmatchable mixed sample: " .. sample.text)
			config.samples[#config.samples + 1] =
				{ text = sample.text, code = sample.code, source = sample.source, font = font }
			cells[#cells + 1] = sample.text .. string.rep(" ", 2 - vim.fn.strdisplaywidth(sample.text))
			if not chosen[sample.source] then
				chosen[sample.source] = sample
			end
		end
		config.lines[row] = table.concat(cells)
	end
	for _, name in ipairs(config.sources) do
		local sample = assert(chosen[name])
		local matches = engine:scan(0, 0, 10000, 1, #config.lines, config.lines, sample.code, nil)
		-- Enter selects the nearest candidate after the origin, wrapping if necessary.
		local target
		for _, match in ipairs(matches) do
			if match.pos[1] > 1 or match.pos[2] > 0 then
				target = match.pos
				break
			end
		end
		config.queries[#config.queries + 1] = sample.code
		config.targets[#config.targets + 1] = target or assert(matches[1]).pos
	end
	vim.fn.writefile({ vim.json.encode(config) }, root .. "/demos/output/mixed-any-config.json")
end
for _, text in ipairs(vim.list_extend(vim.deepcopy(config.lines), { config.title })) do
	for _, char in ipairs(vim.fn.split(text, "\\zs")) do
		assert(fonts.find(char), "missing demo glyph: " .. char)
	end
end
local name = config.scene .. "-" .. config.provider
if config.scene == "ascii" then
	return
end
local tape = {
	"Output demos/output/" .. name .. ".mp4",
	"Require nvim",
	"Source demos/common/style.tape",
	"Hide",
	'Type@1ms "env XDG_CONFIG_HOME=$PWD/demos/output/config XDG_STATE_HOME=$PWD/demos/output/state XDG_CACHE_HOME=$PWD/demos/output/cache NVIM_LOG_FILE=$PWD/demos/output/'
		.. name
		.. '-nvim.log nvim -n -i NONE -u demos/compare-init.lua"',
	"Enter",
	"Sleep 3s",
	"Show",
	"Sleep 1s",
}
if config.scene == "mixed" then
	for _, query in ipairs(config.queries) do
		vim.list_extend(tape, { 'Type "s"', 'Type "' .. query .. '"', "Sleep 800ms", "Enter", "Sleep 1s" })
	end
else
	vim.list_extend(
		tape,
		{ 'Type "s"', 'Type@80ms "' .. config.queries[#config.queries] .. '"', "Sleep 1s", "Enter", "Sleep 1.5s" }
	)
end
vim.list_extend(tape, {
	"Hide",
	'Type@1ms ":lua CompareDemo.verify()"',
	"Enter",
	"Sleep 200ms",
	'Type@1ms ":qa!"',
	"Enter",
	"Sleep 300ms",
})
vim.fn.writefile(tape, root .. "/demos/output/" .. name .. ".tape")
