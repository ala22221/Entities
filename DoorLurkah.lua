local player = game.Players.LocalPlayer
local LatestRoom = game.ReplicatedStorage.GameData.LatestRoom

local room = workspace.CurrentRooms:FindFirstChild(tostring(LatestRoom.Value))
if room then
    room.Door.Sign.Stinker.Shadow.Text = "DONT"
    room.Door.Sign.Stinker.Highlight.Text = "DONT"
end

local oldRoom = LatestRoom.Value
repeat task.wait() until LatestRoom.Value ~= oldRoom

task.wait(50)

local char = player.Character
local hum = char.Humanoid
local root = char.HumanoidRootPart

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
