--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = assert(ReplicatedStorage:WaitForChild("AfterhoursShared", 15), "Shared missing")
local network = assert(shared:WaitForChild("Network", 15), "Network missing")
local utils = assert(shared:WaitForChild("Utils", 15), "Utils missing")
local protocolModule = assert(network:WaitForChild("Protocol", 15), "Protocol missing")
local validationModule = assert(network:WaitForChild("Validation", 15), "Validation missing")
local cleanupModule = assert(utils:WaitForChild("Cleanup", 15), "Cleanup missing")
assert(protocolModule:IsA("ModuleScript") and validationModule:IsA("ModuleScript") and cleanupModule:IsA("ModuleScript"), "Invalid shared module type")
local Protocol = require(protocolModule)
local Validation = require(validationModule)
local Cleanup = require(cleanupModule)
local NetworkController = {}

function NetworkController.new(request: RemoteEvent, response: RemoteEvent, log: any)
	local bag = Cleanup.new()
	local acknowledged = false
	local active = false
	return {
		Name = "NetworkController",
		Start = function(_self: any)
			active = true
			bag:Add(response.OnClientEvent:Connect(function(...)
				if active and not acknowledged and Validation.IsProtocolRequest(Protocol.Version, ...) then
					acknowledged = true
					log.info("Core handshake OK | protocol " .. tostring(Protocol.Version))
				end
			end))
			request:FireServer(Protocol.Version)
			-- Delayed callback is guarded against teardown; no retry/spam.
			task.delay(Protocol.ReadyTimeout, function()
				if active and not acknowledged then log.warn("Core handshake timed out; check server Output") end
			end)
		end,
		Destroy = function(_self: any)
			active = false
			bag:Destroy()
		end,
	}
end

return table.freeze(NetworkController)
