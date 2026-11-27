--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

assert(RunService:IsServer(), "AFTERHOURS server bootstrap must run on the server")
local shared = ReplicatedStorage:WaitForChild("AfterhoursShared", 15)
assert(shared, "AfterhoursShared missing; verify Rojo sync")
local configFolder = shared:WaitForChild("Config", 15)
local utilsFolder = shared:WaitForChild("Utils", 15)
assert(configFolder and utilsFolder, "Shared folders missing")
local configModule = configFolder:WaitForChild("GameConfig", 15)
local loggerModule = utilsFolder:WaitForChild("Logger", 15)
assert(configModule and configModule:IsA("ModuleScript"), "GameConfig missing")
assert(loggerModule and loggerModule:IsA("ModuleScript"), "Logger missing")
local GameConfig = require(configModule)
local Logger = require(loggerModule)
local log = Logger.new("Server", GameConfig.DebugInStudio)

log.info(string.format("Foundation ready | v%s | Phase %s", GameConfig.Version, GameConfig.Phase))
