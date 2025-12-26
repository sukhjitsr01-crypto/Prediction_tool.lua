-- Prediction Tool (Draggable GUI + Clone Prediction + Sliders + Toggle + / -)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

-- Config
local predictionTime = 2
local cloneTransparency = 0.5
local lockedPlayers = {}
local clones = {}

-- GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PredictionToolGUI"
ScreenGui.Parent = game:GetService("CoreGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0,320,0,250)
frame.Position = UDim2.new(0,50,0.3,0)
frame.BackgroundColor3 = Color3.fromRGB(25,25,25)
frame.BackgroundTransparency = 0.3
frame.Active = true
frame.Draggable = true
frame.BorderSizePixel = 0
frame.Parent = ScreenGui

-- Title
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,-50,0,30)
title.Position = UDim2.new(0,10,0,0)
title.BackgroundTransparency = 1
title.Text = "Prediction Tool"
title.TextColor3 = Color3.new(1,1,1)
title.TextScaled = true
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame

-- Toggle + / -
local toggleBtnGUI = Instance.new("TextButton")
toggleBtnGUI.Size = UDim2.new(0,30,0,30)
toggleBtnGUI.Position = UDim2.new(1,-35,0,0)
toggleBtnGUI.Text = "-"
toggleBtnGUI.TextColor3 = Color3.new(1,1,1)
toggleBtnGUI.BackgroundTransparency = 0.5
toggleBtnGUI.TextScaled = true
toggleBtnGUI.Parent = frame

toggleBtnGUI.MouseButton1Click:Connect(function()
	if frame.Visible then
		frame.Visible = false
		toggleBtnGUI.Text = "+"
	else
		frame.Visible = true
		toggleBtnGUI.Text = "-"
	end
end)

-- Player input
local inputBox = Instance.new("TextBox")
inputBox.Size = UDim2.new(0.65,0,0,30)
inputBox.Position = UDim2.new(0,10,0,40)
inputBox.PlaceholderText = "Enter username"
inputBox.TextColor3 = Color3.new(1,1,1)
inputBox.BackgroundTransparency = 0.4
inputBox.BackgroundColor3 = Color3.fromRGB(0,0,0)
inputBox.ClearTextOnFocus = true
inputBox.TextScaled = true
inputBox.Parent = frame

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0.3,0,0,30)
toggleBtn.Position = UDim2.new(0.7,0,0,40)
toggleBtn.Text = "Lock"
toggleBtn.TextColor3 = Color3.new(1,1,1)
toggleBtn.BackgroundTransparency = 0.4
toggleBtn.BackgroundColor3 = Color3.fromRGB(0,170,0)
toggleBtn.TextScaled = true
toggleBtn.Parent = frame

toggleBtn.MouseButton1Click:Connect(function()
	local username = inputBox.Text
	local player = Players:FindFirstChild(username)
	if player and player.Character then
		if lockedPlayers[player] then
			lockedPlayers[player] = nil
			toggleBtn.Text = "Lock"
			toggleBtn.BackgroundColor3 = Color3.fromRGB(0,170,0)
			if clones[player] then
				clones[player]:Destroy()
				clones[player] = nil
			end
		else
			lockedPlayers[player] = true
			toggleBtn.Text = "Unlock"
			toggleBtn.BackgroundColor3 = Color3.fromRGB(170,0,0)
		end
	end
end)

-- Modern slider function
local function createSlider(parent, text, yPos, min, max, initial, callback)
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1,-20,0,20)
	label.Position = UDim2.new(0,10,0,yPos)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.new(1,1,1)
	label.TextScaled = true
	label.Text = text.." : "..string.format("%.2f",initial)
	label.Parent = parent

	local track = Instance.new("Frame")
	track.Size = UDim2.new(1,-20,0,15)
	track.Position = UDim2.new(0,10,0,yPos+25)
	track.BackgroundColor3 = Color3.fromRGB(60,60,60)
	track.Parent = parent

	local handle = Instance.new("Frame")
	handle.Size = UDim2.new((initial-min)/(max-min),1,1,0)
	handle.Position = UDim2.new(0,0,0,0)
	handle.BackgroundColor3 = Color3.fromRGB(0,170,0)
	handle.Parent = track

	local dragging = false
	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
		end
	end)
	handle.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
			local x = math.clamp(input.Position.X - track.AbsolutePosition.X,0,track.AbsoluteSize.X)
			local percent = x / track.AbsoluteSize.X
			handle.Size = UDim2.new(percent,0,1,0)
			local value = min + (max-min)*percent
			label.Text = text.." : "..string.format("%.2f",value)
			callback(value)
		end
	end)
end

createSlider(frame,"Prediction Time",80,0.1,5,predictionTime,function(v) predictionTime=v end)
createSlider(frame,"Clone Transparency",140,0,1,cloneTransparency,function(v) cloneTransparency=v end)

-- Prediction functions
local function PredictPosition(player)
	local char = player.Character
	if not char then return end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	return hrp.Position + hrp.AssemblyLinearVelocity * predictionTime
end

local function UpdateClone(player)
	if not lockedPlayers[player] then return end
	if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then return end
	local pos = PredictPosition(player)
	if not pos then return end

	local clone = clones[player]
	if not clone or not clone.Parent then
		clone = player.Character:Clone()
		clone.Parent = workspace
		clones[player] = clone
		for _,part in pairs(clone:GetDescendants()) do
			if part:IsA("BasePart") then
				part.Transparency = cloneTransparency
				part.CanCollide = false
			elseif part:IsA("Decal") or part:IsA("Accessory") then
				part.Transparency = cloneTransparency
			end
		end
	end
	clone:SetPrimaryPartCFrame(CFrame.new(pos))
end

RunService.RenderStepped:Connect(function()
	for player,_ in pairs(lockedPlayers) do
		UpdateClone(player)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	if clones[player] then
		clones[player]:Destroy()
		clones[player] = nil
	end
	lockedPlayers[player] = nil
end)
