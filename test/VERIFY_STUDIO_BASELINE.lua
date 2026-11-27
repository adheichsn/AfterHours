-- AFTERHOURS Phase 1B: read-only Command Bar check in Edit Mode AFTER sync.
local RunService = game:GetService("RunService")
assert(RunService:IsStudio() and not RunService:IsRunning(), "Edit Mode only")
local map = assert(workspace:FindFirstChild("AfterhoursMap"), "Map missing")
assert(map:FindFirstChild("Lobby"), "Lobby missing")
local shared = assert(game:GetService("ReplicatedStorage"):FindFirstChild("AfterhoursShared"), "Shared missing")
local server = assert(game:GetService("ServerScriptService"):FindFirstChild("AfterhoursServer"), "Server missing")
local client = assert(game:GetService("StarterPlayer").StarterPlayerScripts:FindFirstChild("AfterhoursClient"), "Client missing")
assert(shared:IsA("Folder") and server:IsA("Folder") and client:IsA("Folder"), "Incorrect folder types")
local expected = {
	[shared.Config.GameConfig] = "ModuleScript",
	[shared.Utils.Logger] = "ModuleScript",
	[server.Bootstrap] = "Script",
	[client.Bootstrap] = "LocalScript",
	[shared.Core.Lifecycle] = "ModuleScript",
	[shared.Utils.Cleanup] = "ModuleScript",
	[shared.Network.Protocol] = "ModuleScript",
	[shared.Network.Validation] = "ModuleScript",
	[server.Services.RateLimiter] = "ModuleScript",
	[server.Services.PlayerService] = "ModuleScript",
	[server.Services.RemoteRegistry] = "ModuleScript",
	[server.Services.NetworkService] = "ModuleScript",
	[client.Controllers.NetworkController] = "ModuleScript",
}
local parts, loose, variants, scripts, remotes, packages, materialFolders = 0,0,0,0,0,0,0
for _, obj in ipairs(game:GetDescendants()) do
	if obj:IsA("BasePart") and obj:IsDescendantOf(workspace) then
		parts += 1
		if not obj.Anchored then loose += 1 end
	end
	if obj:IsA("MaterialVariant") then variants += 1 end
	if obj:IsA("Folder") and obj:IsDescendantOf(game:GetService("MaterialService")) then materialFolders += 1 end
	if obj:IsA("LuaSourceContainer") then
		scripts += 1
		assert(expected[obj] == obj.ClassName, "Unexpected script: " .. obj:GetFullName())
	end
	if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") or obj:IsA("UnreliableRemoteEvent") then remotes += 1 end
	if obj:IsA("PackageLink") then packages += 1 end
end
assert(not game:GetService("ReplicatedStorage"):FindFirstChild("AfterhoursRuntime"), "Runtime namespace must not exist in Edit Mode")
assert(parts == 10282 and loose == 0 and variants == 64 and materialFolders == 15, "Building baseline changed")
assert(scripts == 13 and remotes == 0 and packages == 0, "Unexpected code/network count")
assert(game:GetService("HttpService").HttpEnabled == false, "HttpEnabled changed")
assert(workspace.StreamingEnabled and not workspace.AllowThirdPartySales, "Workspace settings changed")
print("[AFTERHOURS][QA] BaseParts=10282 | Unanchored=0 | Variants=64 | MaterialFolders=15 | Scripts=13 | Remotes=0 | Packages=0")
print("[AFTERHOURS][QA] PASS: Phase 1B static sync validation. Runtime QA pending.")
