local Spawner = loadstring(game:HttpGet("https://raw.githubusercontent.com/ala22221/Backups-of-some-stuff/refs/heads/main/Fixed%20Spawner%20by%20DripCapybara.lua"))()


-- Create entity
local entityTable = Spawner.createEntity({
    CustomName = "Deepth", -- Custom name of your entity
    Model = "12932492523", -- Can be GitHub file or rbxassetid
    Speed = 350, -- Percentage, 100 = default Rush speed
    DelayTime = 3, -- Time before starting cycles (seconds)
    HeightOffset = 0,
    CanKill = true,
    KillRange = 50,
    BackwardsMovement = true,
    BreakLights = false,
    FlickerLights = {
        true, -- Enabled/Disabled
        1, -- Time (seconds)
    },
    Cycles = {
        Min = 0,
        Max = 0,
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
            Image1 = "rbxassetid://12294674733", -- Image1 url
            Image2 = "rbxassetid://81717625", -- Image2 url
            Shake = true,
            Sound1 = {
                7056720271, -- SoundId
                { Volume = 0.5 }, -- Sound properties
            },
            Sound2 = {
                79749105379905, -- SoundId
                { Volume = 10 }, -- Sound properties
            },
            Flashing = {
                true, -- Enabled/Disabled
                Color3.fromRGB(0, 0, 255), -- Color
            },
            Tease = {
                true, -- Enabled/Disabled
                Min = 0,
                Max = 1,
            },
        },
    },
    CustomDialog = {"You can", "put your", "custom death", "message here."}, -- Custom death message
})


-----[[  Debug -=- Advanced  ]]-----
entityTable.Debug.OnEntitySpawned = function()
    local Screeeeeeeem = Instance.new("Sound")
    Screeeeeeeem.SoundId = "rbxassetid://7056720271"
    Screeeeeeeem.Name = "GluuuuueUGHAHTYWUH"
    Screeeeeeeem.Parent = workspace
    Screeeeeeeem.Volume = 1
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
