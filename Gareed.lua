local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")

local Plr = Players.LocalPlayer
local LatestRoom = RS.GameData.LatestRoom

local function Killem()
    local Hum = Plr.Character and Plr.Character:FindFirstChildOfClass("Humanoid")
    if Hum then
        Hum.Health = 0
    end
end

local Warn = Instance.new("Sound")
Warn.SoundId = "rbxassetid://4604128025"
Warn.Volume = 10
Warn.Parent = workspace

local PitchyBitch = Instance.new("PitchShiftSoundEffect")
PitchyBitch.Octave = 0.5
PitchyBitch.Parent = Warn

local Spawner = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/ala22221/Backups-of-some-stuff/refs/heads/main/Fixed%20Spawner%20by%20DripCapybara.lua"
))()

local Entity = Spawner.createEntity({
    CustomName = "Gareed(Opened Door)",
    Model = "128332367846866",
    Speed = 0,
    DelayTime = 0,
    HeightOffset = 0,
    CanKill = false,
    KillRange = 50,
    BackwardsMovement = true,
    BreakLights = false,
    FlickerLights = {true, 1},
    Cycles = {Min = 0, Max = 0, WaitTime = 0},
    CamShake = {false, {99, 99, 99, 99}, 100},

    Jumpscare = {
        true,
        {
            Image1 = "rbxassetid://12294674733",
            Image2 = "rbxassetid://81717625",
            Shake = true,
            Sound1 = {7056720271, {Volume = 0.5}},
            Sound2 = {79749105379905, {Volume = 10}},
            Flashing = {true, Color3.fromRGB(0, 0, 255)},
            Tease = {true, Min = 0, Max = 1},
        },
    },

    CustomDialog = {"You can", "put your", "custom death", "message here."}
})

if Entity then
    Entity.Debug.OnEntitySpawned = function()
        Warn:Play()

        local Model = workspace:WaitForChild("Gareed", 3)
        if not Model then return end

        local Opened = false

        local Connection = LatestRoom:GetPropertyChangedSignal("Value"):Connect(function()
            Opened = true
        end)

        task.wait(10)
        Connection:Disconnect()

        if Opened then
            Killem()
        else
            Model:Destroy()
        end
    end

    Entity.Debug.OnEntityDespawned = function()
        Warn:Destroy()
    end

    task.spawn(function()
        Spawner.runEntity(Entity)
    end)
end
