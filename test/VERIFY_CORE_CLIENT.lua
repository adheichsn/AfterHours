-- Fresh Studio Play Test, CLIENT Command Bar only. Wait until bootstrap handshake OK.
-- This test deliberately consumes the local player's ping quota; no game state changes.
local RunService = game:GetService("RunService")
assert(RunService:IsStudio() and RunService:IsRunning() and RunService:IsClient(), "Client Play Test only")
local protocol = require(game.ReplicatedStorage.AfterhoursShared.Network.Protocol)
local runtime = game.ReplicatedStorage:WaitForChild(protocol.Folder, 15)
assert(runtime, "Runtime unavailable")
local ping = runtime:WaitForChild(protocol.Request, 15)
local pong = runtime:WaitForChild(protocol.Response, 15)
assert(ping and pong)
local count = 0
local conn = pong.OnClientEvent:Connect(function(v) if v == protocol.Version then count += 1 end end)
local ok, err = pcall(function()
	-- Refill fully after bootstrap. No other ping clients should run in this client session.
	task.wait(7)
	ping:FireServer("invalid")
	ping:FireServer(protocol.Version, "extra")
	ping:FireServer(protocol.Version)
	for _ = 1, 10 do ping:FireServer(protocol.Version) end
	task.wait(0.75)
	assert(count == 1, "Expected one valid response after two invalid requests, got " .. count)
	task.wait(6)
	ping:FireServer(protocol.Version)
	task.wait(1)
	assert(count == 2, "Expected recovered token bucket response, got " .. count)
end)
conn:Disconnect()
assert(ok, tostring(err))
print("[AFTERHOURS][QA] PASS: live malformed request rejection, spam throttling, recovery")
