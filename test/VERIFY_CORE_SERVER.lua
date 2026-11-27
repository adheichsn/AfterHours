-- Read-only core tests in Studio Play Test, SERVER Command Bar only.
local RunService = game:GetService("RunService")
assert(RunService:IsStudio() and RunService:IsRunning() and RunService:IsServer(), "Server Play Test only")
local shared = game.ReplicatedStorage.AfterhoursShared
local server = game.ServerScriptService.AfterhoursServer
local Protocol = require(shared.Network.Protocol)
local Validation = require(shared.Network.Validation)
local Lifecycle = require(shared.Core.Lifecycle)
local Cleanup = require(shared.Utils.Cleanup)
local RateLimiter = require(server.Services.RateLimiter)
local runtime = game.ReplicatedStorage:FindFirstChild(Protocol.Folder)
assert(runtime and runtime:IsA("Folder") and #runtime:GetChildren() == 2)
assert(runtime.CorePing:IsA("RemoteEvent") and runtime.CorePong:IsA("RemoteEvent"))
assert(Validation.IsProtocolRequest(1, 1))
assert(not Validation.IsProtocolRequest(1))
assert(not Validation.IsProtocolRequest(1, 1, nil))
for _, v in ipairs({"1", {}, true, 0, 2, 1.5, math.huge, -math.huge, 0/0, workspace}) do
	assert(not Validation.IsProtocolRequest(1, v))
end
assert(not Validation.IsProtocolRequest(1, nil))
local t = 0
local limit = RateLimiter.new(3, 0.5, function() return t end)
for _ = 1, 3 do assert(limit:Allow(1)) end
assert(not limit:Allow(1) and limit:Allow(2))
t = 1; assert(not limit:Allow(1))
t = 2; assert(limit:Allow(1) and not limit:Allow(1))
limit:Remove(1); assert(limit:Allow(1))
limit:Clear(); assert(limit:Allow(2))
local bag, seq = Cleanup.new(), {}
bag:Add(function() table.insert(seq, "one") end)
bag:Add(function() table.insert(seq, "two") end)
local signal = Instance.new("BindableEvent")
bag:Add(signal)
local connection = signal.Event:Connect(function() end)
bag:Add(connection)
bag:Destroy(); bag:Destroy()
assert(not connection.Connected and table.concat(seq, ",") == "two,one")
bag:Add(function() table.insert(seq, "late") end)
assert(seq[3] == "late")
local log = { debug = function() end, warn = function(m) warn(m) end }
local events = {}
local function component(name, fail)
	return { Name=name,
		Init=function() table.insert(events,"I"..name) end,
		Start=function() table.insert(events,"S"..name); if fail then error("expected test failure") end end,
		Destroy=function() table.insert(events,"D"..name) end }
end
local m = Lifecycle.new({component("A",false), component("B",false)},log)
assert(m:Run() and m:GetState()=="Running")
assert(not m:Run())
m:Destroy(); m:Destroy()
assert(m:GetState()=="Stopped" and table.concat(events,",")=="IA,IB,SA,SB,DB,DA")
table.clear(events)
local fail = Lifecycle.new({component("A",false), component("B",true)},log)
assert(not fail:Run() and fail:GetState()=="Failed")
assert(table.concat(events,",")=="IA,IB,SA,SB,DB,DA")
fail:Destroy()
assert(#events==6)
table.clear(events)
local bad = component("B",false)
bad.Init = function() table.insert(events,"IB"); error("expected init failure") end
local initFail = Lifecycle.new({component("A",false),bad},log)
assert(not initFail:Run() and table.concat(events,",")=="IA,IB,DB,DA")
print("[AFTERHOURS][QA] PASS: protocol validation, token bucket, cleanup, lifecycle and runtime remotes")
