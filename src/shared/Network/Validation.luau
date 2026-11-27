--!strict
local Validation = {}

function Validation.IsInteger(value: any, minimum: number, maximum: number): boolean
	return typeof(value) == "number" and value == value and value >= minimum and value <= maximum and value % 1 == 0
end

function Validation.IsProtocolRequest(version: number, ...: any): boolean
	if select("#", ...) ~= 1 then return false end
	local value = ...
	return Validation.IsInteger(value, version, version)
end

return table.freeze(Validation)
