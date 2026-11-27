--!strict
local RunService = game:GetService("RunService")

export type Logger = {
	info: (message: string) -> (),
	debug: (message: string) -> (),
	warn: (message: string) -> (),
}

local Logger = {}

function Logger.new(scope: string, debugInStudio: boolean): Logger
	local prefix = string.format("[AFTERHOURS][%s] ", scope)
	return table.freeze({
		info = function(message: string)
			print(prefix .. message)
		end,
		debug = function(message: string)
			if debugInStudio and RunService:IsStudio() then
				print(prefix .. "DEBUG: " .. message)
			end
		end,
		warn = function(message: string)
			warn(prefix .. message)
		end,
	})
end

return table.freeze(Logger)
