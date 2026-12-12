
local Plr = game:GetService("Players").LocalPlayer
local LatestRoom = game.ReplicatedStorage.GameData.LatestRoom
while true do
    LatestRoom.Changed:Wait()
    local First = os.clock()
    LatestRoom.Changed:Wait()
    if os.clock() - First <= 30 then
        local Warn = Instance.new("Sound")
        Warn.SoundId = "rbxassetid://4604128025"
        Warn.Volume = 10
        Warn.Parent = workspace
        local PitchyBitch = Instance.new("PitchShiftSoundEffect")
        PitchyBitch.Octave = 0.5
        PitchyBitch.Parent = Warn
        Warn:Play()
        local Opened = false
        local Connection = LatestRoom.Changed:Connect(function()
            Opened = true
        end)
        task.wait(3)
        Connection:Disconnect()
        Warn:Destroy()
        if Opened then
            local Gareed = game:GetObjects("rbxassetid://107782204796734")[1]
            if Gareed then
                Gareed.Parent = workspace
                local Character = Plr.Character or Plr.CharacterAdded:Wait()
                Gareed:PivotTo(Character.HumanoidRootPart.CFrame)
                Character.Humanoid:TakeDamage(999)

                local Punish = Instance.new("Sound")
                Punish.SoundId = "rbxassetid://140168712779194"
                Punish.Parent = workspace
                Punish:Play()
            end
        end
    end
end
