local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local LOAD_MESSAGE = "🏎️ CAR TROLLER V1 LOAD HO GAYA! AB DEKHO UTHA UTHA KE FENKUNGA FE 🔥"

-- Real Chat Message on Load
task.spawn(function()
	task.wait(1)
	pcall(function()
		if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
			local channel = TextChatService:FindFirstChild("TextChannels")
				and (TextChatService.TextChannels:FindFirstChild("RBXGeneral")
					or TextChatService.TextChannels:GetChildren()[1])
			if channel and channel.SendAsync then
				channel:SendAsync(LOAD_MESSAGE)
				return
			end
		end

		local chatEvents = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
		local sayMessage = chatEvents and chatEvents:FindFirstChild("SayMessageRequest")
		if sayMessage then
			sayMessage:FireServer(LOAD_MESSAGE, "All")
		end
	end)
end)

-- Cleanup old GUI if re-executed
if game.CoreGui:FindFirstChild("CarTrollerV1Gui") then
	game.CoreGui.CarTrollerV1Gui:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CarTrollerV1Gui"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game.CoreGui

local function addCorner(inst, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 8)
	c.Parent = inst
end

local function addStroke(inst, color, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color or Color3.fromRGB(255, 60, 95)
	s.Thickness = thickness or 1.4
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

-- Pill-Style Floating Toggle Button
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Name = "CarTroller_Toggle"
ToggleBtn.Parent = ScreenGui
ToggleBtn.Size = UDim2.new(0, 128, 0, 38)
ToggleBtn.Position = UDim2.new(0.03, 0, 0.80, 0)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
ToggleBtn.Text = "🏎️ CAR V1"
ToggleBtn.TextColor3 = Color3.fromRGB(255, 75, 105)
ToggleBtn.TextSize = 14
ToggleBtn.Font = Enum.Font.GothamBlack
addCorner(ToggleBtn, 19)
addStroke(ToggleBtn, Color3.fromRGB(255, 65, 95), 2)

-- Main Dashboard Window (Wide Tactical Layout)
local MainFrame = Instance.new("Frame")
MainFrame.Name = "CarTroller_MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.Size = UDim2.new(0, 390, 0, 310)
MainFrame.Position = UDim2.new(0.5, -195, 0.5, -155)
MainFrame.BackgroundColor3 = Color3.fromRGB(11, 12, 16)
MainFrame.Visible = false
MainFrame.Active = true
addCorner(MainFrame, 12)
addStroke(MainFrame, Color3.fromRGB(255, 55, 90), 1.8)

-- Top Neon Racing Strip
local TopStrip = Instance.new("Frame")
TopStrip.Parent = MainFrame
TopStrip.Size = UDim2.new(1, 0, 0, 4)
TopStrip.BackgroundColor3 = Color3.fromRGB(255, 55, 90)
TopStrip.BorderSizePixel = 0
addCorner(TopStrip, 4)

-- Top Header Bar
local Header = Instance.new("Frame")
Header.Parent = MainFrame
Header.Size = UDim2.new(1, -20, 0, 42)
Header.Position = UDim2.new(0, 10, 0, 8)
Header.BackgroundColor3 = Color3.fromRGB(18, 20, 27)
Header.BorderSizePixel = 0
addCorner(Header, 8)
addStroke(Header, Color3.fromRGB(40, 45, 60), 1)

local Title = Instance.new("TextLabel")
Title.Parent = Header
Title.Size = UDim2.new(0.65, 0, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "⚡ CAR TROLLER V1"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 16
Title.Font = Enum.Font.GothamBlack
Title.TextXAlignment = Enum.TextXAlignment.Left

local Badge = Instance.new("TextLabel")
Badge.Parent = Header
Badge.Size = UDim2.new(0, 86, 0, 22)
Badge.Position = UDim2.new(1, -96, 0.5, -11)
Badge.BackgroundColor3 = Color3.fromRGB(255, 55, 90)
Badge.Text = "TURBO MODE"
Badge.TextColor3 = Color3.fromRGB(255, 255, 255)
Badge.TextSize = 10
Badge.Font = Enum.Font.GothamBold
addCorner(Badge, 6)

-- Left Column: Telemetry Inputs (3 Stacked Horizontal Strips)
local LeftPanel = Instance.new("Frame")
LeftPanel.Parent = MainFrame
LeftPanel.Size = UDim2.new(0.52, -14, 0, 198)
LeftPanel.Position = UDim2.new(0, 10, 0, 58)
LeftPanel.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
addCorner(LeftPanel, 10)
addStroke(LeftPanel, Color3.fromRGB(38, 44, 58), 1)

local function createInlineInput(parent, yPos, labelText, defaultVal, accentColor)
	local row = Instance.new("Frame")
	row.Parent = parent
	row.Size = UDim2.new(1, -14, 0, 32)
	row.Position = UDim2.new(0, 7, 0, yPos)
	row.BackgroundColor3 = Color3.fromRGB(22, 25, 34)
	addCorner(row, 6)

	local lbl = Instance.new("TextLabel")
	lbl.Parent = row
	lbl.Size = UDim2.new(0.62, 0, 1, 0)
	lbl.Position = UDim2.new(0, 8, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = Color3.fromRGB(200, 210, 230)
	lbl.TextSize = 10
	lbl.Font = Enum.Font.GothamBold
	lbl.TextXAlignment = Enum.TextXAlignment.Left

	local box = Instance.new("TextBox")
	box.Parent = row
	box.Size = UDim2.new(0.34, -4, 0, 24)
	box.Position = UDim2.new(0.66, 0, 0.5, -12)
	box.BackgroundColor3 = Color3.fromRGB(11, 13, 18)
	box.Text = defaultVal
	box.PlaceholderText = defaultVal
	box.TextColor3 = accentColor
	box.TextSize = 13
	box.Font = Enum.Font.GothamBlack
	box.ClearTextOnFocus = false
	addCorner(box, 5)
	addStroke(box, accentColor, 1)

	return box
end

local RadiusInput = createInlineInput(LeftPanel, 8,  "MAX RADIUS", "35", Color3.fromRGB(255, 85, 115))
local MinRadInput = createInlineInput(LeftPanel, 46, "QAREEB MIN", "8",  Color3.fromRGB(0, 230, 180))
local SpeedInput  = createInlineInput(LeftPanel, 84, "ORBIT SPEED","50", Color3.fromRGB(0, 200, 255))
local AirInput    = createInlineInput(LeftPanel, 122,"AIR HEIGHT", "25", Color3.fromRGB(255, 200, 70))
local WaveInput   = createInlineInput(LeftPanel, 160,"WAVE SPEED", "3",  Color3.fromRGB(190, 130, 255))

-- Right Column: Action Controls & Live Radar Status
local RightPanel = Instance.new("Frame")
RightPanel.Parent = MainFrame
RightPanel.Size = UDim2.new(0.48, -12, 0, 198)
RightPanel.Position = UDim2.new(0.52, 2, 0, 58)
RightPanel.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
addCorner(RightPanel, 10)
addStroke(RightPanel, Color3.fromRGB(38, 44, 58), 1)

local DirBtn = Instance.new("TextButton")
DirBtn.Parent = RightPanel
DirBtn.Size = UDim2.new(1, -16, 0, 48)
DirBtn.Position = UDim2.new(0, 8, 0, 10)
DirBtn.BackgroundColor3 = Color3.fromRGB(25, 29, 40)
DirBtn.Text = "DIR: CLOCKWISE\n(GOL GOL)"
DirBtn.TextColor3 = Color3.fromRGB(0, 215, 255)
DirBtn.TextSize = 11
DirBtn.Font = Enum.Font.GothamBold
addCorner(DirBtn, 8)
addStroke(DirBtn, Color3.fromRGB(0, 180, 220), 1.2)

local AutoCircleBtn = Instance.new("TextButton")
AutoCircleBtn.Parent = RightPanel
AutoCircleBtn.Size = UDim2.new(1, -16, 0, 72)
AutoCircleBtn.Position = UDim2.new(0, 8, 0, 66)
AutoCircleBtn.BackgroundColor3 = Color3.fromRGB(28, 32, 44)
AutoCircleBtn.Text = "START TROLL\n[ OFF ]"
AutoCircleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
AutoCircleBtn.TextSize = 14
AutoCircleBtn.Font = Enum.Font.GothamBlack
addCorner(AutoCircleBtn, 10)
addStroke(AutoCircleBtn, Color3.fromRGB(255, 65, 95), 1.6)

local ModeIndicator = Instance.new("TextLabel")
ModeIndicator.Parent = RightPanel
ModeIndicator.Size = UDim2.new(1, -16, 0, 42)
ModeIndicator.Position = UDim2.new(0, 8, 0, 146)
ModeIndicator.BackgroundColor3 = Color3.fromRGB(12, 14, 19)
ModeIndicator.Text = "ENGINE: IDLE"
ModeIndicator.TextColor3 = Color3.fromRGB(160, 170, 195)
ModeIndicator.TextSize = 11
ModeIndicator.Font = Enum.Font.GothamBold
addCorner(ModeIndicator, 8)

-- Bottom Live Telemetry Bar
local InfoBox = Instance.new("TextLabel")
InfoBox.Parent = MainFrame
InfoBox.Size = UDim2.new(1, -20, 0, 36)
InfoBox.Position = UDim2.new(0, 10, 0, 264)
InfoBox.BackgroundColor3 = Color3.fromRGB(18, 20, 27)
InfoBox.Text = "READY // Set values & press START TROLL"
InfoBox.TextColor3 = Color3.fromRGB(0, 230, 180)
InfoBox.TextSize = 11
InfoBox.Font = Enum.Font.GothamBold
InfoBox.TextWrapped = true
addCorner(InfoBox, 8)
addStroke(InfoBox, Color3.fromRGB(40, 45, 60), 1)

-- Smooth Drag (Mouse + Touch)
local function makeDraggable(frame)
	local dragging, dragInput, dragStart, startPos
	frame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)
	frame.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			frame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

makeDraggable(MainFrame)
makeDraggable(ToggleBtn)

local function getMaxRadiusValue()
	return math.clamp(tonumber(RadiusInput.Text) or 35, 2, 200)
end

local function getMinRadiusValue()
	local maxR = getMaxRadiusValue()
	local minR = math.clamp(tonumber(MinRadInput.Text) or 8, 1, 150)
	return math.min(minR, maxR - 1)
end

local function getSpeedValue()
	return math.clamp(tonumber(SpeedInput.Text) or 50, 1, 100)
end

local function getAirHeightValue()
	return math.clamp(tonumber(AirInput.Text) or 25, 0, 200)
end

local function getWaveSpeedValue()
	return math.clamp(tonumber(WaveInput.Text) or 3, 1, 20)
end

local clockwise = true
local currentAngle = 0
local wavePhase = 0
local centerPos = nil
local autoCircleEnabled = false

DirBtn.MouseButton1Click:Connect(function()
	clockwise = not clockwise
	if clockwise then
		DirBtn.Text = "DIR: CLOCKWISE\n(GOL GOL)"
		DirBtn.TextColor3 = Color3.fromRGB(0, 215, 255)
	else
		DirBtn.Text = "DIR: COUNTER-CW\n(REVERSE)"
		DirBtn.TextColor3 = Color3.fromRGB(255, 190, 70)
	end
end)

local function getCurrentWaveRadius()
	local maxR = getMaxRadiusValue()
	local minR = getMinRadiusValue()
	local blend = (math.sin(wavePhase) + 1) * 0.5
	return minR + ((maxR - minR) * blend)
end

local function stepWaveCircle(stepDegrees, waveStep)
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end

	if not centerPos then
		centerPos = root.Position
	end

	local dirSign = clockwise and 1 or -1
	currentAngle = (currentAngle + (stepDegrees * dirSign)) % 360
	wavePhase = (wavePhase + waveStep) % (math.pi * 2)

	local rad = math.rad(currentAngle)
	local activeRadius = getCurrentWaveRadius()
	local airHeight = getAirHeightValue()

	local targetPos = Vector3.new(
		centerPos.X + math.cos(rad) * activeRadius,
		centerPos.Y + airHeight,
		centerPos.Z + math.sin(rad) * activeRadius
	)

	local tangentRad = rad + (clockwise and (math.pi / 2) or -(math.pi / 2))
	local lookTarget = targetPos + Vector3.new(math.cos(tangentRad), 0, math.sin(tangentRad))

	root.AssemblyLinearVelocity = Vector3.zero
	root.CFrame = CFrame.lookAt(targetPos, lookTarget)

	local modeTag = (math.cos(wavePhase) < 0) and "QAREEB" or "PEECHEE"
	ModeIndicator.Text = "PHASE: " .. modeTag
	ModeIndicator.TextColor3 = (modeTag == "QAREEB") and Color3.fromRGB(255, 85, 115) or Color3.fromRGB(0, 230, 180)
	InfoBox.Text = string.format("ACTIVE // Radius: %.1f | Air: +%d | Spd: %d", activeRadius, airHeight, getSpeedValue())
end

ToggleBtn.MouseButton1Click:Connect(function()
	MainFrame.Visible = not MainFrame.Visible
end)

AutoCircleBtn.MouseButton1Click:Connect(function()
	autoCircleEnabled = not autoCircleEnabled
	if autoCircleEnabled then
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		centerPos = root and root.Position or centerPos

		AutoCircleBtn.Text = "STOP TROLL\n[ ON ]"
		AutoCircleBtn.BackgroundColor3 = Color3.fromRGB(220, 40, 75)

		task.spawn(function()
			while autoCircleEnabled do
				local dt = RunService.Heartbeat:Wait()
				local spd = getSpeedValue()
				local waveSpd = getWaveSpeedValue()
				local degPerSec = spd * 12
				local waveRadPerSec = waveSpd * 0.85
				stepWaveCircle(degPerSec * dt, waveRadPerSec * dt)
			end
		end)
	else
		centerPos = nil
		AutoCircleBtn.Text = "START TROLL\n[ OFF ]"
		AutoCircleBtn.BackgroundColor3 = Color3.fromRGB(28, 32, 44)
		ModeIndicator.Text = "ENGINE: IDLE"
		ModeIndicator.TextColor3 = Color3.fromRGB(160, 170, 195)
		InfoBox.Text = "PAUSED // Press START TROLL to resume"
	end
end)
