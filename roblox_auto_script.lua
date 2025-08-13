
-- auto_all.lua
-- Script รันอัตโนมัติสำหรับ Roblox

game:IsLoaded()
wait(10)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer

-- Events
local UnitEvent = ReplicatedStorage:WaitForChild("Networking"):WaitForChild("UnitEvent")
local skipWaveEvent = ReplicatedStorage:WaitForChild("Networking"):WaitForChild("SkipWaveEvent")
local retryEvent = ReplicatedStorage:WaitForChild("Networking"):WaitForChild("EndScreen"):WaitForChild("VoteEvent")
local matchRestartEvent = ReplicatedStorage:WaitForChild("Networking"):WaitForChild("MatchRestartSettingEvent")

-- GUI & Folder
local yenLabel = player:WaitForChild("PlayerGui"):WaitForChild("Hotbar"):WaitForChild("Main"):WaitForChild("Yen")
local unitsFolder = workspace:WaitForChild("Units")
local waveLabel = player.PlayerGui.HUD.Map:WaitForChild("WavesAmount")

local hasRendered = false

-- Unit mapping
local unitIDs = {
    ["Quetzalcoatl"] = 268,
    ["Leo"] = 260,
    ["Newsman"] = 266,
    ["Hei"] = 264,
    ["Ali"] = 262
}

local spawnPosition = Vector3.new(-320, 15, -202)

-- Functions
local function getYenAmount()
    local numberString = yenLabel.Text:gsub("[^%d]", "")
    return tonumber(numberString) or 0
end

local function tryRenderOneUnit()
    for name, id in pairs(unitIDs) do
        UnitEvent:FireServer("Render", {name, id, spawnPosition, 0})
        task.wait(1)
        if #unitsFolder:GetChildren() > 0 then return true end
    end
    return false
end

local function upgradeUnits()
    for _, unit in pairs(unitsFolder:GetChildren()) do
        UnitEvent:FireServer("Upgrade", unit.Name)
        task.wait(0.3)
    end
end

local function startMatch()
    ReplicatedStorage.Networking.Summer.SummerLTMEvent:FireServer("Create")
    wait(3)
    ReplicatedStorage.Networking.LobbyEvent:FireServer("StartMatch")
end

local function getCurrentWave()
    local content = waveLabel.ContentText or "0/∞"
    local waveStr = content:match("^(%d+)")
    return tonumber(waveStr) or 0
end

-- Start match immediately
startMatch()

-- Unit loop
task.spawn(function()
    while true do
        local yen = getYenAmount()
        if #unitsFolder:GetChildren() == 0 then hasRendered = false end
        if yen > 2000 and not hasRendered then
            hasRendered = tryRenderOneUnit()
        elseif hasRendered then
            upgradeUnits()
        end
        task.wait(1)
    end
end)

-- Skip wave loop
task.spawn(function()
    while true do
        pcall(function() skipWaveEvent:FireServer("Skip") end)
        task.wait(1)
    end
end)

-- Retry loop
task.spawn(function()
    while true do
        local gui = player:FindFirstChild("PlayerGui")
        local actualButton = gui and gui:FindFirstChild("EndScreen") 
                            and gui.EndScreen:FindFirstChild("Holder") 
                            and gui.EndScreen.Holder:FindFirstChild("Buttons") 
                            and gui.EndScreen.Holder.Buttons:FindFirstChild("Retry") 
                            and gui.EndScreen.Holder.Buttons.Retry:FindFirstChild("Button")
        if actualButton and actualButton.Visible then
            retryEvent:FireServer("Retry")
        end
        task.wait(1)
    end
end)

-- Vote Restart loop
task.spawn(function()
    while true do
        if getCurrentWave() >= 10 then
            matchRestartEvent:FireServer("Vote")
            print("โหวต Restart แล้วที่ Wave: "..getCurrentWave())
        end
        task.wait(1)
    end
end)
