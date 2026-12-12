
local Plr = game:GetService("Players").LocalPlayer
local LatestRoom = game.ReplicatedStorage.GameData.LatestRoom

local Warn = Instance.new("Sound")
Warn.SoundId = "rbxassetid://4604128025"
Warn.Volume = 10
Warn.Parent = workspace

local PitchyBitch = Instance.new("PitchShiftSoundEffect")
PitchyBitch.Octave = 0.5
PitchyBitch.Parent = Warn

local Spawner = loadstring(game:HttpGet("https://raw.githubusercontent.com/ala22221/Backups-of-some-stuff/refs/heads/main/Fixed%20Spawner%20by%20DripCapybara.lua"))()

local entityTable = Spawner.createEntity({
    CustomName = "Gareed",
    Model = "107782204796",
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

    CustomDialog = {"You can", "put your", "custom death", "message here."},
})

entityTable.Debug.OnEntitySpawned = function()
    Warn:Play()

    local Opened = false
    local Connection = LatestRoom.Changed:Connect(function()
        Opened = true
    end)

    task.wait(10)
    Connection:Disconnect()

    if Opened then
        Plr.Character.Humanoid:TakeDamage(999)

        local Punish = Instance.new("Sound")
        Punish.SoundId = "rbxassetid://140168712779194"
        Punish.Volume = 1
        Punish.Parent = workspace
        Punish:Play()
    else
        workspace.Gareed:Destroy()
    end
    end
end

entityTable.Debug.OnDeath = function()
    warn("Player has died.")
end

Spawner.runEntity(entityTable)
