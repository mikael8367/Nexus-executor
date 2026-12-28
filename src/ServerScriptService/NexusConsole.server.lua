-- Nexus Executor: server-side diagnostic command handler
-- Replace 0 with your Roblox UserId before publishing.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AUTHORIZED_USER_IDS = {
    [0] = true, -- TODO: replace with your numeric Roblox UserId
}

local remoteFolder = ReplicatedStorage:FindFirstChild("NexusRemotes")
if not remoteFolder then
    remoteFolder = Instance.new("Folder")
    remoteFolder.Name = "NexusRemotes"
    remoteFolder.Parent = ReplicatedStorage
end

local commandEvent = remoteFolder:FindFirstChild("CommandRequest")
if not commandEvent then
    commandEvent = Instance.new("RemoteFunction")
    commandEvent.Name = "CommandRequest"
    commandEvent.Parent = remoteFolder
end

local commands = {}

commands.help = function()
    return "Available commands: help, ping, time"
end

commands.ping = function()
    return "Pong — server connection is active."
end

commands.time = function()
    return "Server time: " .. os.date("!%Y-%m-%d %H:%M:%S UTC")
end

commandEvent.OnServerInvoke = function(player, commandName)
    if not AUTHORIZED_USER_IDS[player.UserId] then
        return false, "Access denied."
    end

    if typeof(commandName) ~= "string" or #commandName > 24 then
        return false, "Invalid command."
    end

    local normalized = string.lower(commandName)
    local handler = commands[normalized]
    if not handler then
        return false, "Unknown command. Type help."
    end

    local ok, result = pcall(handler, player)
    if not ok then
        warn("[NexusExecutor] Command error:", result)
        return false, "Command failed. Check server output."
    end

    return true, tostring(result)
end

Players.PlayerRemoving:Connect(function(_player)
    -- Reserved for future per-player session cleanup.
end)
