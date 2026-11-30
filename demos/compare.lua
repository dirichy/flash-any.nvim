-- Shared fixtures for recordings and isolated-process measurements.
local scene = assert(vim.env.COMPARE_SCENE, "set COMPARE_SCENE to ascii, long or mixed")
local provider = assert(vim.env.COMPARE_PROVIDER, "set COMPARE_PROVIDER to any, flash or zh")
local config = { scene = scene, provider = provider, lines = {}, queries = {} }
if scene == "ascii" then
	assert(provider == "any" or provider == "flash")
	config.title = "Dense ASCII: identical text and input"
	for _ = 1, 20 do
		config.lines[#config.lines + 1] = string.rep("sssssample", 8)
	end
	config.queries = { "s", "sa", "sam", "samp", "sampl", "sample" }
elseif scene == "long" then
	assert(provider == "any" or provider == "zh")
	config.title = "Long Flypy input: interleaved readings"
	config.lines = {
		"诗人走过石桥，老师正在试着解释故事。",
		"城市里的食堂，时常传来熟悉的笑声。",
		"实验室的时钟，提醒同事及时记录事实。",
		"石桥边的诗人开始认真记录城市里的故事",
		"石桥边的诗人开始认真记录山村里的故事",
		"石桥边的诗人开始认真阅读城市里的故事",
		"石桥边的诗人开始认真记录城市里的生活",
	}
	local query = "uiqnbmdeuirfkduirf"
	for i = 1, #query do
		config.queries[i] = query:sub(1, i)
	end
elseif scene == "mixed" then
	assert(provider == "any")
	config.title = "All sources. Million-entry dictionary support."
	config.sources = { "latin", "pinyin", "japanese", "korean", "nerdfont", "latex", "emoji" }
else
	error("unknown comparison scene: " .. scene)
end
config.sources = config.sources
	or (scene == "ascii" and {} or { { name = "pinyin", scheme = scene == "long" and "flypy" or nil } })
config.binary = vim.fn.getcwd() .. "/demos/output/compare-" .. scene .. ".bin"
return config
