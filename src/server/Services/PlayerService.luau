--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Cleanup = require(ReplicatedStorage.AfterhoursShared.Utils.Cleanup)

type PlayerState = { Character: Model?, Bag: Cleanup.Bag }
local PlayerService = {}

function PlayerService.new(log: any)
	local bag = Cleanup.new()
	local states: { [Player]: PlayerState } = {}
	local function remove(player: Player)
		local state = states[player]
		if not state then return end
		states[player] = nil
		state.Bag:Destroy()
	end
	local function add(player: Player)
		if states[player] or player.Parent ~= Players then return end
		local state: PlayerState = { Character = nil, Bag = Cleanup.new() }
		states[player] = state
		state.Bag:Add(player.CharacterAdded:Connect(function(character)
			if states[player] == state then state.Character = character end
		end))
		state.Bag:Add(player.CharacterRemoving:Connect(function(character)
			if states[player] == state and state.Character == character then state.Character = nil end
		end))
		state.Character = player.Character
	end
	return {
		Name = "PlayerService",
		Start = function(_self: any)
			bag:Add(Players.PlayerAdded:Connect(add))
			bag:Add(Players.PlayerRemoving:Connect(remove))
			for _, player in ipairs(Players:GetPlayers()) do add(player) end
			log.debug("Player lifecycle connected")
		end,
		HasPlayer = function(_self: any, player: Player): boolean
			return states[player] ~= nil and player.Parent == Players
		end,
		GetCharacter = function(_self: any, player: Player): Model?
			local state = states[player]
			return if state then state.Character else nil
		end,
		Destroy = function(_self: any)
			bag:Destroy()
			for _, state in pairs(states) do state.Bag:Destroy() end
			table.clear(states)
		end,
	}
end

return table.freeze(PlayerService)
