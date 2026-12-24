
--========================================================
-- HARDCORE A-60' (BLUE) - FULL STANDALONE VERSION
-- Original model: 14826206904
-- CanKill: false (custom kill system handles deaths)
-- Face: ParticleEmitter
--========================================================

-- SERVICES
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local RandomGenerator = Random.new()

--========================================================
-- SETTINGS
--========================================================

local MODEL_ID = "14826206904" -- Original A-60 model, blue recolored at runtime

local SPEED = 350
local DELAY_TIME = 3
local HEIGHT_OFFSET = 0.5

local DETECTION_RANGE = 50
local RESPAWN_TIME = 680

local CAN_KILL = false

local DEATH_HINT = {
    "You died to an enitity designated as A-60'",
    "It can Appear after A-60, a loud scream will announce its presence",
    "When you hear it spawn you must stay out of its reach as soon as possible",
    "It knows exactly where you are so hiding in different places will not work.."
}

--========================================================
-- STATE
--========================================================

local Library

local Entity = nil
local EntityActive = false
local KillTriggered = false

local A60Model = nil
local RushNew = nil

local FaceAnimationRunning = false
local DetectionRunning = false


--========================================================
-- A-60' BLUE VARIANT VISUALS
--========================================================

local BLUE = Color3.fromRGB(0, 0, 255)
local BlueDescendantConnection = nil

local function applyBlueToInstance(object)
    if not object or not object.Parent then
        return
    end

    pcall(function()
        if object:IsA("BasePart") then
            object.Color = BLUE
        elseif object:IsA("PointLight")
            or object:IsA("SpotLight")
            or object:IsA("SurfaceLight") then
            object.Color = BLUE
        elseif object:IsA("ParticleEmitter") then
            object.Color = ColorSequence.new(BLUE)
        elseif object:IsA("Beam") or object:IsA("Trail") then
            object.Color = ColorSequence.new(BLUE)
        elseif object:IsA("Highlight") then
            object.FillColor = BLUE
            object.OutlineColor = BLUE
        elseif object:IsA("Fire") then
            object.Color = BLUE
            object.SecondaryColor = BLUE
        elseif object:IsA("Smoke") then
            object.Color = BLUE
        elseif object:IsA("Sparkles") then
            object.SparkleColor = BLUE
        elseif object:IsA("Decal") or object:IsA("Texture") then
            object.Color3 = BLUE
        elseif object:IsA("ImageLabel") or object:IsA("ImageButton") then
            object.ImageColor3 = BLUE
        elseif object:IsA("UIStroke") then
            object.Color = BLUE
        elseif object:IsA("TextLabel")
            or object:IsA("TextButton")
            or object:IsA("TextBox") then
            object.TextColor3 = BLUE
        elseif object:IsA("ColorCorrectionEffect") then
            object.TintColor = BLUE
        end

        if object:IsA("Sound") and object.Name == "Close" then
            object.PlaybackSpeed = 1
        end
    end)
end

local function applyBlueToEntity(root)
    if not root then
        return
    end

    applyBlueToInstance(root)

    for _, object in ipairs(root:GetDescendants()) do
        applyBlueToInstance(object)
    end

    if BlueDescendantConnection then
        BlueDescendantConnection:Disconnect()
        BlueDescendantConnection = nil
    end

    BlueDescendantConnection = root.DescendantAdded:Connect(function(object)
        applyBlueToInstance(object)
        for _, child in ipairs(object:GetDescendants()) do
            applyBlueToInstance(child)
        end
    end)
end

local function stopBlueEntityWatcher()
    if BlueDescendantConnection then
        BlueDescendantConnection:Disconnect()
        BlueDescendantConnection = nil
    end
end

--========================================================
-- FIXED SPAWNER LOADER
--========================================================

local function loadFixedSpawner()
    if Library then
        return Library
    end

    local url =
        "https://raw.githubusercontent.com/ala22221/Backups-of-some-stuff/refs/heads/main/Fixed%20Spawner%20by%20DripCapybara.lua"

    local source = game:HttpGet(url)

    if type(source) ~= "string" or #source == 0 then
        error("[A-60'] Fixed Spawner download failed")
    end

    local first = source:find("-- Camera Shake", 1, true)
    local last = source:find("-- Player Detection", first or 1, true)

    if first and last then
        local safeCameraBlock = [[
-- Camera Shake
local shakeConfig = entityTable.Config and entityTable.Config.CamShake
local primaryPart = entityModel and entityModel.PrimaryPart
local shaker = ModuleScripts.MainGame and ModuleScripts.MainGame.camShaker
local playerRoot = getPlayerRoot()

if shakeConfig and shakeConfig[1] == true
    and type(shakeConfig[2]) == "table"
    and tonumber(shakeConfig[3])
    and tonumber(shakeConfig[3]) > 0
    and primaryPart and primaryPart.Parent
    and playerRoot and playerRoot.Parent
    and shaker and type(shaker.ShakeOnce) == "function" then

    local maxDistance = tonumber(shakeConfig[3])
    local distance = (playerRoot.Position - primaryPart.Position).Magnitude

    if distance <= maxDistance then
        local args = table.clone(shakeConfig[2])
        local baseMagnitude = tonumber(args[1])

        if baseMagnitude then
            args[1] = math.max(
                0,
                baseMagnitude / maxDistance * (maxDistance - distance)
            )

            pcall(function()
                shaker:ShakeOnce(table.unpack(args))
            end)
        end
    end
end

]]

        source =
            source:sub(1, first - 1)
            .. safeCameraBlock
            .. source:sub(last)
    end

    if type(loadstring) ~= "function" then
        error("[A-60'] loadstring is unavailable")
    end

    local compiled, compileError = loadstring(source)

    if not compiled then
        error("[A-60'] Spawner compile error: " .. tostring(compileError))
    end

    Library = compiled()

    if type(Library) ~= "table"
        or type(Library.createEntity) ~= "function"
        or type(Library.runEntity) ~= "function" then

        Library = nil
        error("[A-60'] Invalid Fixed Spawner library")
    end

    return Library
end

--========================================================
-- ORIGINAL DEATH MESSAGE FUNCTION
--========================================================

local function DEATHMESSAGE(messages, cause)
    task.spawn(function()
        for i = 1, 50 do
            task.wait()

            pcall(function()
                local stats = ReplicatedStorage:FindFirstChild("GameStats")
                local playerStats =
                    stats and stats:FindFirstChild("Player_" .. LocalPlayer.Name)

                local total = playerStats and playerStats:FindFirstChild("Total")
                local deathCause = total and total:FindFirstChild("DeathCause")

                if deathCause then
                    deathCause.Value = cause
                end

                local remotes = ReplicatedStorage:FindFirstChild("RemotesFolder")
                local deathHint = remotes and remotes:FindFirstChild("DeathHint")

                if deathHint and type(firesignal) == "function" then
                    firesignal(deathHint.OnClientEvent, messages, "Blue")
                end
            end)
        end
    end)
end

--========================================================
-- ORIGINAL ACHIEVEMENT FUNCTION
--========================================================

local function FireHardcoreAchievement()
    local env = getgenv and getgenv() or _G

    local remotes = ReplicatedStorage:FindFirstChild("RemotesFolder")
    local event = remotes and remotes:FindFirstChild("AchievementUnlock")

    if not event then
        warn("[A-60'] AchievementUnlock remote missing")
        return
    end

    local data = {
        BadgeId = tonumber(env.BadgeId) or 0,
        ComingSoon = false,
        Reason = tostring(env.Reason or ""),
        Order = tonumber(env.Order) or 0,
        AutoCheck = false,
        Hidden = false,
        Secret = false,
        Title = tostring(env.Title or "Achievement"),
        Image = tostring(env.Image or ""),
        Name = tostring(env.Name or env.Title or "Achievement"),
        Category = tonumber(env.Category) or 10,
        Desc = tostring(env.Description or ""),
        Legacy = false,
        Theme = env.Theme or "",
        Meta = false
    }

    if type(firesignal) == "function" then
        pcall(function()
            firesignal(event.OnClientEvent, data)
        end)
    end
end

--========================================================
-- A-60 JUMPSCARE SOUND
-- Original source uses a downloaded custom sound asset.
--========================================================

local function downloadJumpscareSound()
    local url =
        "https://github.com/DripCapybara/Doors-Modes/blob/main/HardcoreMode/A-60jumpscare%20%281%29.mp3?raw=true"

    local assetFunction =
        getcustomasset or getsynasset

    if not assetFunction then
        warn("[A-60'] Custom asset functions unavailable")
        return nil
    end

    if not (writefile and game.HttpGet) then
        warn("[A-60'] File download functions unavailable")
        return nil
    end

    local fileName = "A60_Prime_Blue_Jumpscare.mp3"

    local success, result = pcall(function()
        local audio = game:HttpGet(url)

        if type(audio) ~= "string" or #audio == 0 then
            error("Empty audio download")
        end

        writefile(fileName, audio)
        return assetFunction(fileName)
    end)

    if not success then
        warn("[A-60'] Jumpscare sound download failed:", result)
        return nil
    end

    local sound = Instance.new("Sound")
    sound.Name = "A60PrimeJumpscare"
    sound.SoundId = "rbxassetid://98295014528644"
    sound.PlaybackSpeed = 1.2
    sound.Volume = 6

    return sound
end

local JumpscareSound = downloadJumpscareSound()

--========================================================
-- FIND THE REAL SPAWNED RUSHNEW
--========================================================

local function findRushNew(callbackArgument)
    if typeof(callbackArgument) == "Instance" then
        if callbackArgument.Name == "RushNew" then
            return callbackArgument.Parent, callbackArgument
        end

        local found =
            callbackArgument:FindFirstChild("RushNew", true)

        if found then
            return callbackArgument, found
        end
    end

    -- Search workspace for the actual entity.
    for _, object in ipairs(workspace:GetDescendants()) do
        if object.Name == "RushNew" then
            local parent = object.Parent

            if parent then
                return parent, object
            end
        end
    end

    return nil, nil
end

local function getRushPart(rush)
    if not rush then
        return nil
    end

    if rush:IsA("BasePart") then
        return rush
    end

    if rush:IsA("Model") then
        return rush.PrimaryPart
            or rush:FindFirstChildWhichIsA("BasePart", true)
    end

    return rush:FindFirstChildWhichIsA("BasePart", true)
end

--========================================================
-- PARTICLE EMITTER FACE ANIMATION
--========================================================

local function animateFace(rush)
    FaceAnimationRunning = true

    task.spawn(function()
        local imageContainer =
            rush:FindFirstChild("IMAGEIDS", true)

        local main =
            rush:FindFirstChild("Main", true)

        local face =
            main and main:FindFirstChild("Face", true)

        if not imageContainer then
            warn("[A-60'] IMAGEIDS not found")
            FaceAnimationRunning = false
            return
        end

        if not face then
            warn("[A-60'] Main.Face not found")
            FaceAnimationRunning = false
            return
        end

        if not face:IsA("ParticleEmitter") then
            warn("[A-60'] Face is not a ParticleEmitter:", face.ClassName)
            FaceAnimationRunning = false
            return
        end

        print("[A-60'] ParticleEmitter face found")

        while EntityActive
            and FaceAnimationRunning
            and rush.Parent do

            local images = {}

            for _, object in ipairs(imageContainer:GetDescendants()) do
                local image

                if object:IsA("StringValue") then
                    image = object.Value
                elseif object:IsA("Decal") or object:IsA("Texture") then
                    image = object.Texture
                elseif object:IsA("ImageLabel")
                    or object:IsA("ImageButton") then

                    image = object.Image
                else
                    local ok, value = pcall(function()
                        return object.Image
                    end)

                    if ok then
                        image = value
                    end

                    if not image then
                        image = object:GetAttribute("Image")
                    end
                end

                if type(image) == "string" and image ~= "" then
                    table.insert(images, image)
                end
            end

            if #images == 0 then
                warn("[A-60'] IMAGEIDS contains no readable images")
                break
            end

            face.Texture =
                images[RandomGenerator:NextInteger(1, #images)]

            RunService.Heartbeat:Wait()
            task.wait(RandomGenerator:NextNumber(0, 0.07))
        end

        FaceAnimationRunning = false
    end)
end

--========================================================
-- CAMERA SHAKE
--========================================================

local function createCameraShaker()
    local module = ReplicatedStorage:FindFirstChild("CameraShaker")

    if not module then
        warn("[A-60'] ReplicatedStorage.CameraShaker missing")
        return nil
    end

    local success, shakerModule = pcall(require, module)

    if not success then
        warn("[A-60'] CameraShaker require failed:", shakerModule)
        return nil
    end

    local camera = workspace.CurrentCamera

    if not camera then
        return nil
    end

    local shaker = shakerModule.new(
        Enum.RenderPriority.Camera.Value,
        function(cf)
            local currentCamera = workspace.CurrentCamera

            if currentCamera and currentCamera.Parent then
                pcall(function()
                    currentCamera.CFrame =
                        currentCamera.CFrame * cf
                end)
            end
        end
    )

    shaker:Start()

    return shaker
end

--========================================================
-- ORIGINAL CUSTOM JUMPSCARE
--========================================================

local function playA60Jumpscare(character)
    if not character or not character.Parent then
        return
    end

    local humanoid =
        character:FindFirstChildWhichIsA("Humanoid")

    local root =
        character:FindFirstChild("HumanoidRootPart")

    if not humanoid or not root then
        return
    end

    local playerGui =
        LocalPlayer:WaitForChild("PlayerGui")

    -- Original GUI structure.
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "A60PrimeJumpscare"
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.IgnoreGuiInset = true
    screenGui.ResetOnSpawn = false
    screenGui.Parent = playerGui

    local jumpscareEnd = Instance.new("ImageLabel")
    jumpscareEnd.Name = "JumpscareEnd"
    jumpscareEnd.Parent = screenGui
    jumpscareEnd.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    jumpscareEnd.BackgroundTransparency = 1
    jumpscareEnd.Position = UDim2.new(0.468161434, 0, 0.455128193, 0)
    jumpscareEnd.Size = UDim2.new(0.0636771321, 0, 0.0884615406, 0)
    jumpscareEnd.Image = "rbxassetid://0"
    jumpscareEnd.ImageColor3 = BLUE
    jumpscareEnd.ZIndex = 2

    local full = Instance.new("ImageLabel")
    full.Name = "Full"
    full.Parent = screenGui
    full.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    full.BackgroundTransparency = 1
    full.Position = UDim2.new(-0.0609865487, 0, -0.224358946, 0)
    full.Size = UDim2.new(1.12197304, 0, 1.44743586, 0)
    full.Image = "http://www.roblox.com/asset/?id=11151804223"
    full.ImageTransparency = 1
    full.ZIndex = 1

    -- Clone the actual A-60 RushNew for the jumpscare.
    local scareModel = nil

    if RushNew and RushNew.Parent then
        scareModel = RushNew:Clone()
    end

    if scareModel then
        scareModel.Name = "A-60'_SCARE"
        scareModel.Parent = workspace

        for _, object in ipairs(scareModel:GetDescendants()) do
            if object:IsA("Sound") then
                object:Destroy()
            end
        end
    end

    -- Original sound.
    if JumpscareSound then
        local sound = JumpscareSound:Clone()
        sound.Parent = workspace
        sound.Volume = 6
        sound:Play()
        Debris:AddItem(sound, 15)
    end

    -- Original camera shake.
    local shaker = createCameraShaker()

    if shaker then
        pcall(function()
            shaker:ShakeOnce(25, 25, 0, 4, 90, 60)
        end)
    end

    -- Red color effect.
    local colorCorrection = Instance.new("ColorCorrectionEffect")
    colorCorrection.Parent = Lighting

    TweenService:Create(
        colorCorrection,
        TweenInfo.new(0.5),
        {
            Brightness = 0.2,
            Contrast = 0.2,
            Saturation = -0.2,
            TintColor = BLUE
        }
    ):Play()

    -- Move scare model toward the player.
    local scarePart = getRushPart(scareModel)

    if scarePart then
        local targetCFrame = root.CFrame * CFrame.new(0, -1.2, -5)

        task.spawn(function()
            local start = os.clock()
            local duration = 0.5

            while scareModel
                and scareModel.Parent
                and os.clock() - start < duration do

                local alpha =
                    math.clamp((os.clock() - start) / duration, 0, 1)

                local current = getRushPart(scareModel)

                if not current then
                    break
                end

                current.CFrame = current.CFrame:Lerp(
                    targetCFrame,
                    0.8
                )

                RunService.RenderStepped:Wait()
            end
        end)
    end

    task.wait(0.5)

    -- Show final face image.
    local scareFace =
        scareModel
        and scareModel:FindFirstChild("Face", true)

    if scareFace and scareFace:IsA("ParticleEmitter") then
        jumpscareEnd.Image = scareFace.Texture
    elseif scareFace and scareFace:IsA("Decal") then
        jumpscareEnd.Image = scareFace.Texture
    elseif scareFace and scareFace:IsA("ImageLabel") then
        jumpscareEnd.Image = scareFace.Image
    end

    TweenService:Create(
        jumpscareEnd,
        TweenInfo.new(0.5),
        {
            Size = full.Size,
            Position = full.Position,
            Rotation = math.random(-20, 20)
        }
    ):Play()

    TweenService:Create(
        colorCorrection,
        TweenInfo.new(10),
        {
            Brightness = 0,
            Contrast = 0,
            Saturation = 0,
            TintColor = Color3.fromRGB(255, 255, 255)
        }
    ):Play()

    -- Original death hint and damage.
    DEATHMESSAGE(DEATH_HINT, "A-60'")

    if humanoid and humanoid.Health > 0 then
        humanoid:TakeDamage(100)
    end

    task.wait(0.5)

    TweenService:Create(
        jumpscareEnd,
        TweenInfo.new(0.5),
        {
            ImageTransparency = 1
        }
    ):Play()

    Debris:AddItem(screenGui, 2)

    if scareModel then
        Debris:AddItem(scareModel, 1)
    end

    Debris:AddItem(colorCorrection, 12)
end

--========================================================
-- ORIGINAL KILL DETECTOR
--========================================================

local function checkA60Player()
    if not EntityActive or KillTriggered then
        return
    end

    local character = LocalPlayer.Character

    if not character or character:GetAttribute("Hiding") then
        return
    end

    local root =
        character:FindFirstChild("HumanoidRootPart")

    local rushPart = getRushPart(RushNew)

    if not root or not rushPart then
        return
    end

    local direction = root.Position - rushPart.Position

    if direction.Magnitude > DETECTION_RANGE
        or direction.Magnitude == 0 then
        return
    end

    -- Match the original ray detection behavior.
    local ray = Ray.new(
        rushPart.Position,
        direction.Unit * DETECTION_RANGE
    )

    local hit = workspace:FindPartOnRay(ray, RushNew)

    if not hit or not hit:IsDescendantOf(character) then
        return
    end

    -- Original Seek protection.
    if workspace:FindFirstChild("SeekMovingNewClone") then
        return
    end

    KillTriggered = true

    print("[A-60'] Player detected. Starting jumpscare.")

    for _, object in ipairs(RushNew:GetDescendants()) do
        if object:IsA("Sound") then
            object:Destroy()
        end
    end

    task.spawn(function()
        local success, err = pcall(function()
            playA60Jumpscare(character)
        end)

        if not success then
            warn("[A-60'] Jumpscare error:", err)

            -- Fallback if the custom jumpscare errors.
            local humanoid =
                character:FindFirstChildWhichIsA("Humanoid")

            if humanoid then
                DEATHMESSAGE(DEATH_HINT, "A-60'")
                humanoid:TakeDamage(100)
            end
        end
    end)
end

--========================================================
-- SPAWN CALLBACK
--========================================================

local function onEntitySpawned(callbackArgument)
    EntityActive = true
    KillTriggered = false

    FaceAnimationRunning = false

    local deadline = os.clock() + 15

    repeat
        A60Model, RushNew = findRushNew(callbackArgument)

        if not RushNew then
            task.wait(0.2)
        end
    until RushNew or os.clock() >= deadline

    if not RushNew then
        warn("[A-60'] Could not find spawned RushNew")
        return
    end

    print("[A-60'] Found RushNew:", RushNew:GetFullName())

    -- Rename the spawned outer entity while keeping the internal RushNew
    -- object name intact for the spawner and the custom detector.
    if A60Model and A60Model ~= RushNew then
        pcall(function()
            A60Model.Name = "A-60'"
        end)
    end

    -- Recolor every visual effect and force all Close sounds to normal speed.
    applyBlueToEntity(A60Model or RushNew)


    local staticSound =
        RushNew:FindFirstChild("Static", true)

    if staticSound and staticSound:IsA("Sound") then
        staticSound.Pitch = 1.6
        staticSound:Play()
    end

    -- Face animation.
    animateFace(RushNew)

    -- Player detection loop.
    DetectionRunning = true

    task.spawn(function()
        while EntityActive
            and DetectionRunning
            and RushNew
            and RushNew.Parent do

            task.wait(0.5)
            checkA60Player()
        end
    end)
end

--========================================================
-- DESPAWN CALLBACK
--========================================================

local function onEntityDespawned()
    stopBlueEntityWatcher()
    EntityActive = false
    DetectionRunning = false
    FaceAnimationRunning = false

    A60Model = nil
    RushNew = nil

    local sound = Instance.new("Sound")
    sound.Volume = 10
    sound.Pitch = 0.1
    sound.SoundId = "rbxassetid://7757472223"
    sound.Parent = workspace
    sound:Play()

    Debris:AddItem(sound, 25)

    local effect = Instance.new("ColorCorrectionEffect")
    effect.Name = "Despawn"
    effect.TintColor = BLUE
    effect.Saturation = -0.7
    effect.Contrast = 0.2
    effect.Parent = Lighting

    TweenService:Create(
        effect,
        TweenInfo.new(15),
        {
            TintColor = Color3.fromRGB(255, 255, 255),
            Saturation = 0,
            Contrast = 0
        }
    ):Play()

    Debris:AddItem(effect, 40)

    -- Original survival achievement.
    local env = getgenv and getgenv() or _G

    if env.death == true then
        env.Title = "Why Are You Blue?"
        env.Description = "I Dont Think This is A-60"
        env.Reason = "Meet The Blue MultiMonster"
        env.BadgeId = 11480662116
        env.Category = 10

        FireHardcoreAchievement()
    end
end

--========================================================
-- CREATE AND RUN A-60
--========================================================

local function spawnA60()
    if EntityActive then
        warn("[A-60'] Already active")
        return
    end

    local success, err = pcall(function()
        local library = loadFixedSpawner()

        local config = {
            Model = MODEL_ID,
            Speed = SPEED,
            DelayTime = DELAY_TIME,
            HeightOffset = HEIGHT_OFFSET,

            -- Keep the original custom kill system.
            CanKill = CAN_KILL,

            FlickerLights = {
                false,
                4
            },

            Cycles = {
                Min = 4,
                Max = 4,
                WaitTime = 0.05
            },

            CamShake = {
                true,
                {30, 30, 0.1, 1},
                50
            },

            Jumpscare = {
                false,
                {
                    Image1 = "rbxassetid://11394048190",
                    Image2 = "rbxassetid://11395251069",
                    Shake = true,
                    Sound1 = {10483790459, {Volume = 0.5}},
                    Sound2 = {10483837590, {Volume = 0.5}},
                    Flashing = {
                        true,
                        BLUE
                    },
                    Tease = {
                        Min = 1,
                        Max = 3,
                        true
                    }
                }
            },

            CustomDialog = DEATH_HINT
        }

        Entity = library.createEntity(config)

        if not Entity then
            error("createEntity returned nil")
        end

        if not Entity.Debug then
            error("Entity.Debug is missing")
        end

        Entity.Debug.OnEntitySpawned = onEntitySpawned
        Entity.Debug.OnEntityDespawned = = function()
                Model.End.PlayOnRemove = false
            end
        Entity.Debug.OnEntityStartMoving = function()
            print("[A-60'] Started moving")
        end

        library.runEntity(Entity)
    end)

    if not success then
        EntityActive = false
        DetectionRunning = false
        FaceAnimationRunning = false

        warn("[A-60'] Spawn error:", err)
    end
end
print("[Hardcore A-60'] Blue full standalone script loaded")
task.wait(1)
spawnA60()
