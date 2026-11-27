--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage.AfterhoursShared
local Protocol = require(shared.Network.Protocol)
local Validation = require(shared.Network.Validation)
local Cleanup = require(shared.Utils.Cleanup)
local RateLimiter = require(script.Parent.RateLimiter)
local RemoteRegistry = require(script.Parent.RemoteRegistry)
local NetworkService = {}

function NetworkService.new(playerService: any, log: any)
	local bag = Cleanup.new()
	-- Three initial requests, then one token every two seconds. Invalid requests also cost a token.
	local limiter = RateLimiter.new(3, 0.5)
	local registry: any = nil
	return {
		Name = "NetworkService",
		Init = function(_self: any)
			registry = RemoteRegistry.new()
			local request = registry:CreateEvent(Protocol.Request) :: RemoteEvent
			local response = registry:CreateEvent(Protocol.Response) :: RemoteEvent
			bag:Add(Players.PlayerRemoving:Connect(function(player)
				limiter:Remove(player.UserId)
			end))
			bag:Add(request.OnServerEvent:Connect(function(player, ...)
				if not playerService:HasPlayer(player) then return end
				if not limiter:Allow(player.UserId) then return end
				if not Validation.IsProtocolRequest(Protocol.Version, ...) then return end
				-- No client-supplied identity, arbitrary echo, state changes, or rewards.
				response:FireClient(player, Protocol.Version)
			end))
		end,
		Start = function(_self: any)
			registry:Publish()
			log.debug("Core remotes published")
		end,
		Destroy = function(_self: any)
			bag:Destroy()
			limiter:Clear()
			if registry then registry:Destroy(); registry = nil end
		end,
	}
end

return table.freeze(NetworkService)
