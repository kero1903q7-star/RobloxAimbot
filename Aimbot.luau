-- Legit Lock-On (Team Safe)
-- StarterPlayerScripts | LocalScript

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local lp = Players.LocalPlayer
local cam = workspace.CurrentCamera

local LOCK_KEY = Enum.KeyCode.L
local MAX_DISTANCE = 120
local SMOOTH = 10

local locked = false
local target = nil

local function getRoot(char)
	return char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso"))
end

local function isEnemy(plr)
	if not lp.Team or not plr.Team then
		return true -- takım sistemi yoksa herkes düşman sayılır
	end
	return lp.Team ~= plr.Team
end

local function getNearestEnemy()
	local myChar = lp.Character
	local myRoot = getRoot(myChar)
	if not myRoot then return nil end

	local nearest, bestDist = nil, math.huge

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= lp and isEnemy(plr) then
			local ch = plr.Character
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			local root = getRoot(ch)

			if hum and hum.Health > 0 and root then
				local dist = (root.Position - myRoot.Position).Magnitude
				if dist < MAX_DISTANCE and dist < bestDist then
					bestDist = dist
					nearest = root
				end
			end
		end
	end

	return nearest
end

-- L tuşu toggle
UIS.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == LOCK_KEY then
		locked = not locked
		if locked then
			target = getNearestEnemy()
		else
			target = nil
		end
	end
end)

-- kamera kilidi
RunService.RenderStepped:Connect(function(dt)
	if locked and target and target.Parent then
		local pos = target.Position
		local camCF = cam.CFrame
		local goal = CFrame.new(camCF.Position, pos)
		cam.CFrame = camCF:Lerp(goal, dt * SMOOTH)
	else
		target = nil
	end
end)
