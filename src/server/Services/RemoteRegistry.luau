--!strict
-- Server-created runtime namespace, never mapped by Rojo or saved in Edit Mode.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Protocol = require(ReplicatedStorage.AfterhoursShared.Network.Protocol)
local RemoteRegistry = {}

function RemoteRegistry.new()
	assert(not ReplicatedStorage:FindFirstChild(Protocol.Folder), "Unexpected existing runtime namespace; stop and inspect")
	local folder = Instance.new("Folder")
	folder.Name = Protocol.Folder
	local events: { [string]: RemoteEvent } = {}
	local published = false
	local destroyed = false
	return {
		CreateEvent = function(_self: any, name: string): RemoteEvent
			assert(not published and not destroyed and not events[name], "Remote registry already published or duplicate event")
			local event = Instance.new("RemoteEvent")
			event.Name = name
			event.Parent = folder
			events[name] = event
			return event
		end,
		Publish = function(_self: any)
			assert(not destroyed and not published and not ReplicatedStorage:FindFirstChild(Protocol.Folder), "Cannot publish runtime namespace")
			published = true
			folder.Parent = ReplicatedStorage
		end,
		Destroy = function(_self: any)
			if destroyed then return end
			destroyed = true
			folder:Destroy()
			table.clear(events)
		end,
	}
end

return table.freeze(RemoteRegistry)
