local M = {}

---@class FlashAnySourceModule
---@field build fun(opts: table): FlashAnySourceDefinition
---@field version? string|number

---Require and validate the declaration without constructing dictionaries.
---@param name string
---@return FlashAnySourceModule
function M.load(name)
	local source = require("flash-any.sources." .. name)
	if type(source) == "function" then
		return { build = source }
	end
	assert(
		type(source) == "table" and type(source.build) == "function",
		"source module must return a function or a table with build: " .. name
	)
	local version = source.version
	assert(
		version == nil
			or (type(version) == "string" and version ~= "")
			or (type(version) == "number" and version == version and math.abs(version) ~= math.huge),
		"source version must be a nonempty string or a finite number: " .. name
	)
	return source
end

return M
