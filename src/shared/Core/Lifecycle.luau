--!strict
-- Explicit dependency order. Hooks must be synchronous and non-yielding.
export type Component = {
	Name: string,
	Init: ((any) -> ())?,
	Start: ((any) -> ())?,
	Destroy: ((any) -> ())?,
}
export type Manager = {
	Run: (self: Manager) -> (boolean, string?),
	Destroy: (self: Manager) -> (),
	GetState: (self: Manager) -> string,
}
local Lifecycle = {}

function Lifecycle.new(components: { Component }, log: any): Manager
	local ordered = table.clone(components)
	local names: { [string]: boolean } = {}
	for _, component in ipairs(ordered) do
		assert(component.Name ~= "" and not names[component.Name], "Duplicate/empty component name")
		names[component.Name] = true
	end
	local initialized: { Component } = {}
	local state = "New"
	local function teardown()
		for i = #initialized, 1, -1 do
			local component = initialized[i]
			if component.Destroy then
				local ok, err = pcall(component.Destroy, component)
				if not ok then
					log.warn("Cleanup failed: " .. component.Name .. " | " .. tostring(err))
				end
			end
		end
		table.clear(initialized)
	end
	local manager: Manager = {
		Run = function(_self)
			if state ~= "New" then
				return false, "Lifecycle cannot run from " .. state
			end
			state = "Initializing"
			local ok, err = pcall(function()
				for _, component in ipairs(ordered) do
					-- Include partially initialized components in rollback.
					table.insert(initialized, component)
					if component.Init then component:Init() end
				end
				state = "Starting"
				for _, component in ipairs(ordered) do
					if component.Start then component:Start() end
					log.debug("Started " .. component.Name)
				end
			end)
			if not ok then
				state = "Failed"
				teardown()
				return false, tostring(err)
			end
			state = "Running"
			return true, nil
		end,
		Destroy = function(_self)
			if state == "Stopped" or state == "Stopping" then return end
			assert(state ~= "Initializing" and state ~= "Starting", "Lifecycle hooks must not re-enter manager")
			state = "Stopping"
			teardown()
			state = "Stopped"
		end,
		GetState = function(_self)
			return state
		end,
	}
	return manager
end

return table.freeze(Lifecycle)
