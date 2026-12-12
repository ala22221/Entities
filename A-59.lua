local Spawner = loadstring(game:HttpGet("https://raw.githubusercontent.com/ala22221/Backups-of-some-stuff/refs/heads/main/Fixed%20Spawner%20by%20DripCapybara.lua"))()


-- Create entity
local entityTable = Spawner.createEntity({
    CustomName = "A-59!?!?!?", -- Custom name of your entity
    Model = "11379072534", -- Can be GitHub file or rbxassetid
    Speed = 350, -- Percentage, 100 = default Rush speed
    DelayTime = 10, -- Time before starting cycles (seconds)
    HeightOffset = 0,
    CanKill = true,
    KillRange = 50,
    BackwardsMovement = false,
    BreakLights = true,
    FlickerLights = {
        true, -- Enabled/Disabled
        1, -- Time (seconds)
    },
    Cycles = {
        Min = 4,
        Max = 8,
        WaitTime = 0,
    },
    CamShake = {
        true, -- Enabled/Disabled
        {99, 99, 99, 99}, -- Shake values (don't change if you don't know)
        100, -- Shake start distance (from Entity to you)
    },
    Jumpscare = {
        true, -- Enabled/Disabled
        {
            Image1 = "rbxassetid://11278626246", -- Image1 url
            Image2 = "rbxassetid://12209846393", -- Image2 url
            Shake = true,
            Sound1 = {
                9125712595, -- SoundId
                { Volume = 0.5 }, -- Sound properties
            },
            Sound2 = {
                139639579473440, -- SoundId
                { Volume = 0.5 }, -- Sound properties
            },
            Flashing = {
                true, -- Enabled/Disabled
                Color3.fromRGB(170, 0, 0), -- Color
            },
            Tease = {
                true, -- Enabled/Disabled
                Min = 1,
                Max = 3,
            },
        },
    },
    CustomDialog = {"You can", "put your", "custom death", "message here."}, -- Custom death message
})


-----[[  Debug -=- Advanced  ]]-----
entityTable.Debug.OnEntitySpawned = function()
    local Screeeeeeeem = Instance.new("Sound")
    Screeeeeeeem.SoundId = "rbxassetid://9125712444"
    Screeeeeeeem.Volume = 1
    Screeeeeeeem.Name = "HolyScreaaaam"
    Screeeeeeeem.Parent = workspace
    local PitchyBitch = Instance.new("PitchShiftSoundEffect")
    PitchyBitch.Octave = 0.5
    PitchyBitch.Parent = Screeeeeeeem
    Screeeeeeeem:Play()
end

entityTable.Debug.OnEntityDespawned = function()
    print("Entity has despawned:", entityTable)
end

entityTable.Debug.OnEntityStartMoving = function()
    print("Entity has started moving:", entityTable)
end

entityTable.Debug.OnEntityFinishedRebound = function()
    print("Entity has finished rebound:", entityTable)
end

entityTable.Debug.OnEntityEnteredRoom = function(room)
    print("Entity:", entityTable, "has entered room:", room)
end

entityTable.Debug.OnLookAtEntity = function()
    print("Player has looked at entity:", entityTable)
end

entityTable.Debug.OnDeath = function()
    warn("Player has died.")
end
------------------------------------


-- Run the created entity
Spawner.runEntity(entityTable)
