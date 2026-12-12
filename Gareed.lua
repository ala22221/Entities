local Plr = game:GetService("Players").LocalPlayer
local LatestRoom = game.ReplicatedStorage.GameData.LatestRoom
task.spawn(function()
    while true do
        LatestRoom.Changed:Wait()
        local Warn = Instance.new("Sound")
        Warn.SoundId = "rbxassetid://4604128025"
        Warn.Name = "GreedWarnEh"
        Warn.Parent = workspace
        Warn.Volume = 10
        local PitchyBitch = Instance.new("PitchShiftSoundEffect")
        PitchyBitch.Octave = 0.5
        PitchyBitch.Parent = Warn
        Warn:Play()
        LatestRoom.Changed:Wait()
        LatestRoom.Changed:Wait()
        local Objects = game:GetObjects("rbxassetid://107782204796734")
        local Gareed = Objects[1]
        if Gareed then
            Gareed.Parent = workspace
            local Character = Plr.Character or Plr.CharacterAdded:Wait()
            local Root = Character:WaitForChild("HumanoidRootPart")
            if Gareed:IsA("Model") then
                Gareed:PivotTo(Root.CFrame)
            elseif Gareed:IsA("BasePart") then
                Gareed.CFrame = Root.CFrame
            end
            Character:WaitForChild("Humanoid"):TakeDamage(999)
            local Punish = Instance.new("Sound")
            Punish.SoundId = "rbxassetid://140168712779194"
            Punish.Name = "Punishment"
            Punish.Parent = workspace
            Punish.Volume = 1
            Punish:Play()
        end
    end
end)
