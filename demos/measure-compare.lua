-- Run each provider in a separate process; prepare its dictionary first.
vim.opt.lines = 24
vim.opt.columns = 80
dofile(vim.fn.getcwd() .. "/demos/compare-init.lua")
local demo = CompareDemo
assert(demo.config.scene ~= "mixed", "mixed is a coverage demo, not a benchmark")
for round = 1, 8 do
	demo.updates, demo.jumps = {}, {}
	vim.api.nvim_feedkeys(demo.config.queries[#demo.config.queries] .. "\r", "t", false)
	demo.jump()
	demo.verify(demo.config.scene .. "-" .. demo.config.provider .. "-benchmark-verification.json")
	if round == 1 then
		demo.samples = {}
	else
		for _, item in ipairs(demo.updates) do
			local samples = demo.samples[item.pattern] or {}
			demo.samples[item.pattern] = samples
			samples[#samples + 1] = item.ms
		end
	end
end
local measurements = {}
for _, pattern in ipairs(demo.config.queries) do
	local samples = assert(demo.samples[pattern])
	table.sort(samples)
	measurements[#measurements + 1] =
		{ pattern = pattern, median_ms = samples[math.ceil(#samples / 2)], samples_ms = samples }
end
local revisions = {}
for name, path in pairs({
	flash = vim.env.FLASH_NVIM_PATH or ".dev/flash.nvim",
	zh = vim.env.FLASH_ZH_PATH or ".dev/flash-zh.nvim",
}) do
	local result = vim.system({ "git", "-C", path, "rev-parse", "HEAD" }, { text = true }):wait()
	revisions[name] = result.code == 0 and vim.trim(result.stdout) or "unavailable"
end
local report = {
	measurements = measurements,
	revisions = revisions,
	neovim = vim.version(),
	window = { width = vim.api.nvim_win_get_width(0), height = vim.api.nvim_win_get_height(0) },
	config = demo.config,
	timing = "Flash.State.update wall ms, one warmup and seven runs; excludes terminal presentation, input queue, startup and dictionary build",
}
local path = "demos/output/" .. demo.config.scene .. "-" .. demo.config.provider .. "-benchmark.json"
vim.fn.writefile({ vim.json.encode(report) }, path)
print(path)
