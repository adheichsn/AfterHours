--!strict
export type Task = RBXScriptConnection | Instance | (() -> ())
export type Bag = {
	Add: (self: Bag, item: Task) -> (),
	Destroy: (self: Bag) -> (),
}
local Cleanup = {}

local function dispose(item: Task)
	local ok, err = pcall(function()
		if typeof(item) == "RBXScriptConnection" then
			(item :: RBXScriptConnection):Disconnect()
		elseif typeof(item) == "Instance" then
			(item :: Instance):Destroy()
		else
			(item :: () -> ())()
		end
	end)
	if not ok then warn("[AFTERHOURS][Cleanup] " .. tostring(err)) end
end

function Cleanup.new(): Bag
	local tasks: { Task } = {}
	local closed = false
	return {
		Add = function(_self, item)
			if closed then
				dispose(item)
			else
				table.insert(tasks, item)
			end
		end,
		Destroy = function(_self)
			if closed then return end
			closed = true
			for i = #tasks, 1, -1 do dispose(tasks[i]) end
			table.clear(tasks)
		end,
	}
end

return table.freeze(Cleanup)
