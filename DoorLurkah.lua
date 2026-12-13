local player = game.Players.LocalPlayer
local LatestRoom = game.ReplicatedStorage.GameData.LatestRoom

while true do
    local oldRoom = LatestRoom.Value
    local room = workspace.CurrentRooms:FindFirstChild(tostring(oldRoom - 1))
    local sign = room and room.Door.Sign.Stinker

    if sign then
        sign.Shadow.Text = "DONT"
        sign.Highlight.Text = "DONT"
    end

    local start = os.clock()

    repeat task.wait()
    until LatestRoom.Value ~= oldRoom or os.clock() - start >= 50

    if LatestRoom.Value ~= oldRoom then
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")

        if hum and root then
            local lurker = game:GetObjects("rbxassetid://13304485288")[1]
            lurker.Parent = workspace
            lurker:PivotTo(root.CFrame * CFrame.new(0, 0, 8))

            task.wait(1)
            root.Anchored = true

            local anim = Instance.new("Animation")
            anim.AnimationId = "rbxassetid://10096088747"
            hum:LoadAnimation(anim):Play()

            local sound = Instance.new("Sound", root)
            sound.SoundId = "rbxassetid://93093877629089"
            sound.Volume = 5
            sound:Play()

            task.wait(1)
            hum.Health = 0
        end

        break
    else
        if sign then
            sign.Shadow.Text = "SAFE"
            sign.Highlight.Text = "SAFE"
        end

        local sound = Instance.new("Sound", workspace)
        sound.SoundId = "rbxassetid://108341393667115"
        sound.Volume = 5
        sound:Play()
    end
end
