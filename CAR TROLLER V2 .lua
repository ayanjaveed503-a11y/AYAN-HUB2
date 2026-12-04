local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local LOAD_MESSAGE = "🚨 CAR TROLLER V2! ALL TARGET 🔥"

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
if game.CoreGui:FindFirstChild("CarTrollerV2Gui") then
	game.CoreGui.CarTrollerV2Gui:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CarTrollerV2Gui"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game.CoreGui

local function addCorner(inst, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 8)
	c.Parent = inst
end

local function addStroke(inst, color, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color or Color3.fromRGB(255, 165, 30)
	s.Thickness = thickness or 1.4
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

-- Floating Badge Toggle Button
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Name = "CarTrollerV2_Toggle"
ToggleBtn.Parent = ScreenGui
ToggleBtn.Size = UDim2.new(0, 134, 0, 38)
ToggleBtn.Position = UDim2.new(0.03, 0, 0.72, 0)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(12, 16, 22)
ToggleBtn.Text = "🚨 CAR V2"
ToggleBtn.TextColor3 = Color3.fromRGB(255, 180, 40)
ToggleBtn.TextSize = 14
ToggleBtn.Font = Enum.Font.GothamBlack
addCorner(ToggleBtn, 12)
addStroke(ToggleBtn, Color3.fromRGB(255, 165, 30), 2)

-- Main Split-Deck Window
local MainFrame = Instance.new("Frame")
MainFrame.Name = "CarTrollerV2_MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.Size = UDim2.new(0, 420, 0, 336)
MainFrame.Position = UDim2.new(0.5, -210, 0.5, -168)
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 13, 18)
MainFrame.Visible = false
MainFrame.Active = true
addCorner(MainFrame, 12)
addStroke(MainFrame, Color3.fromRGB(255, 165, 30), 1.8)

-- Header Bar
local Header = Instance.new("Frame")
Header.Parent = MainFrame
Header.Size = UDim2.new(1, -20, 0, 42)
Header.Position = UDim2.new(0, 10, 0, 10)
Header.BackgroundColor3 = Color3.fromRGB(17, 22, 30)
Header.BorderSizePixel = 0
addCorner(Header, 8)
addStroke(Header, Color3.fromRGB(36, 46, 62), 1)

local Title = Instance.new("TextLabel")
Title.Parent = Header
Title.Size = UDim2.new(0.68, 0, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "🚨 CAR TROLLER V2 // MADE BY AYANUU"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 14
Title.Font = Enum.Font.GothamBlack
Title.TextXAlignment = Enum.TextXAlignment.Left

local ListHeaderBtn = Instance.new("TextButton")
ListHeaderBtn.Parent = Header
ListHeaderBtn.Size = UDim2.new(0, 96, 0, 26)
ListHeaderBtn.Position = UDim2.new(1, -106, 0.5, -13)
ListHeaderBtn.BackgroundColor3 = Color3.fromRGB(28, 36, 48)
ListHeaderBtn.Text = "LIST: OPEN"
ListHeaderBtn.TextColor3 = Color3.fromRGB(255, 185, 50)
ListHeaderBtn.TextSize = 10
ListHeaderBtn.Font = Enum.Font.GothamBold
addCorner(ListHeaderBtn, 6)
addStroke(ListHeaderBtn, Color3.fromRGB(255, 165, 30), 1)

-- Left Deck: Target Selector + All/Clear Bar
local ListCard = Instance.new("Frame")
ListCard.Parent = MainFrame
ListCard.Size = UDim2.new(0.54, -14, 0, 226)
ListCard.Position = UDim2.new(0, 10, 0, 60)
ListCard.BackgroundColor3 = Color3.fromRGB(15, 19, 26)
addCorner(ListCard, 10)
addStroke(ListCard, Color3.fromRGB(34, 43, 58), 1)

local SelectAllBtn = Instance.new("TextButton")
SelectAllBtn.Parent = ListCard
SelectAllBtn.Size = UDim2.new(0.5, -10, 0, 26)
SelectAllBtn.Position = UDim2.new(0, 8, 0, 8)
SelectAllBtn.BackgroundColor3 = Color3.fromRGB(22, 115, 78)
SelectAllBtn.Text = "☑ ALL"
SelectAllBtn.TextColor3 = Color3.fromRGB(240, 255, 248)
SelectAllBtn.TextSize = 11
SelectAllBtn.Font = Enum.Font.GothamBlack
addCorner(SelectAllBtn, 6)

local ClearAllBtn = Instance.new("TextButton")
ClearAllBtn.Parent = ListCard
ClearAllBtn.Size = UDim2.new(0.5, -10, 0, 26)
ClearAllBtn.Position = UDim2.new(0.5, 2, 0, 8)
ClearAllBtn.BackgroundColor3 = Color3.fromRGB(120, 34, 52)
ClearAllBtn.Text = "☐ CLEAR"
ClearAllBtn.TextColor3 = Color3.fromRGB(255, 240, 245)
ClearAllBtn.TextSize = 11
ClearAllBtn.Font = Enum.Font.GothamBlack
addCorner(ClearAllBtn, 6)

local PlayerScroll = Instance.new("ScrollingFrame")
PlayerScroll.Parent = ListCard
PlayerScroll.Size = UDim2.new(1, -16, 1, -48)
PlayerScroll.Position = UDim2.new(0, 8, 0, 40)
PlayerScroll.BackgroundColor3 = Color3.fromRGB(10, 13, 18)
PlayerScroll.BorderSizePixel = 0
PlayerScroll.ScrollBarThickness = 4
PlayerScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
PlayerScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
addCorner(PlayerScroll, 8)
addStroke(PlayerScroll, Color3.fromRGB(30, 38, 52), 1)

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Parent = PlayerScroll
UIListLayout.Padding = UDim.new(0, 4)
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder

local UIPadding = Instance.new("UIPadding")
UIPadding.Parent = PlayerScroll
UIPadding.PaddingTop = UDim.new(0, 4)
UIPadding.PaddingBottom = UDim.new(0, 4)
UIPadding.PaddingLeft = UDim.new(0, 4)
UIPadding.PaddingRight = UDim.new(0, 4)

-- Right Deck: Distance, Speed & Loop Triggers
local RightPanel = Instance.new("Frame")
RightPanel.Parent = MainFrame
RightPanel.Size = UDim2.new(0.46, -12, 0, 226)
RightPanel.Position = UDim2.new(0.54, 2, 0, 60)
RightPanel.BackgroundColor3 = Color3.fromRGB(15, 19, 26)
addCorner(RightPanel, 10)
addStroke(RightPanel, Color3.fromRGB(34, 43, 58), 1)

local function createParamBox(parent, yPos, labelText, defaultVal, color)
	local boxWrap = Instance.new("Frame")
	boxWrap.Parent = parent
	boxWrap.Size = UDim2.new(1, -16, 0, 44)
	boxWrap.Position = UDim2.new(0, 8, 0, yPos)
	boxWrap.BackgroundColor3 = Color3.fromRGB(20, 25, 34)
	addCorner(boxWrap, 7)

	local lbl = Instance.new("TextLabel")
	lbl.Parent = boxWrap
	lbl.Size = UDim2.new(0.56, 0, 1, 0)
	lbl.Position = UDim2.new(0, 8, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = Color3.fromRGB(210, 220, 238)
	lbl.TextSize = 10
	lbl.Font = Enum.Font.GothamBold
	lbl.TextXAlignment = Enum.TextXAlignment.Left

	local input = Instance.new("TextBox")
	input.Parent = boxWrap
	input.Size = UDim2.new(0.38, -4, 0, 28)
	input.Position = UDim2.new(0.62, 0, 0.5, -14)
	input.BackgroundColor3 = Color3.fromRGB(10, 13, 18)
	input.Text = defaultVal
	input.PlaceholderText = defaultVal
	input.TextColor3 = color
	input.TextSize = 13
	input.Font = Enum.Font.GothamBlack
	input.ClearTextOnFocus = false
	addCorner(input, 6)
	addStroke(input, color, 1)

	return input
end

local DistInput = createParamBox(RightPanel, 8, "BEHIND DIST", "4", Color3.fromRGB(45, 225, 155))
local SpeedInput = createParamBox(RightPanel, 58, "LOOP SPEED", "50", Color3.fromRGB(255, 185, 40))

local OneClickBtn = Instance.new("TextButton")
OneClickBtn.Parent = RightPanel
OneClickBtn.Size = UDim2.new(1, -16, 0, 48)
OneClickBtn.Position = UDim2.new(0, 8, 0, 110)
OneClickBtn.BackgroundColor3 = Color3.fromRGB(215, 115, 20)
OneClickBtn.Text = "⚡ STRIKE TICKED"
OneClickBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
OneClickBtn.TextSize = 12
OneClickBtn.Font = Enum.Font.GothamBlack
addCorner(OneClickBtn, 8)
addStroke(OneClickBtn, Color3.fromRGB(255, 205, 90), 1.2)

local AutoBehindBtn = Instance.new("TextButton")
AutoBehindBtn.Parent = RightPanel
AutoBehindBtn.Size = UDim2.new(1, -16, 0, 48)
AutoBehindBtn.Position = UDim2.new(0, 8, 0, 166)
AutoBehindBtn.BackgroundColor3 = Color3.fromRGB(24, 32, 44)
AutoBehindBtn.Text = "AUTO LOOP\n[ OFF ]"
AutoBehindBtn.TextColor3 = Color3.fromRGB(220, 230, 245)
AutoBehindBtn.TextSize = 11
AutoBehindBtn.Font = Enum.Font.GothamBlack
addCorner(AutoBehindBtn, 8)
addStroke(AutoBehindBtn, Color3.fromRGB(45, 225, 155), 1.2)

-- Bottom Live Status Bar
local InfoBox = Instance.new("TextLabel")
InfoBox.Parent = MainFrame
InfoBox.Size = UDim2.new(1, -20, 0, 34)
InfoBox.Position = UDim2.new(0, 10, 0, 294)
InfoBox.BackgroundColor3 = Color3.fromRGB(17, 22, 30)
InfoBox.Text = "Select targets with ☑ then press STRIKE TICKED or AUTO LOOP"
InfoBox.TextColor3 = Color3.fromRGB(255, 185, 50)
InfoBox.TextSize = 11
InfoBox.Font = Enum.Font.GothamBold
InfoBox.TextWrapped = true
addCorner(InfoBox, 8)
addStroke(InfoBox, Color3.fromRGB(36, 46, 62), 1)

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

local tickedPlayers = {} -- [Player] = true
local tickButtons = {}
local listCollapsed = false
local cycleCursor = 0

local function getBackDist()
	return math.clamp(tonumber(DistInput.Text) or 4, 1, 30)
end

local function getSpeedValue()
	return math.clamp(tonumber(SpeedInput.Text) or 50, 1, 100)
end

local function getActiveTickedPlayers()
	local list = {}
	for plr, isTicked in pairs(tickedPlayers) do
		if isTicked and plr.Parent == Players and plr ~= LocalPlayer then
			local tChar = plr.Character
			if tChar and tChar:FindFirstChild("HumanoidRootPart") then
				table.insert(list, plr)
			end
		end
	end
	return list
end

local function countTicked()
	local n = 0
	for plr, isTicked in pairs(tickedPlayers) do
		if isTicked and plr.Parent == Players and plr ~= LocalPlayer then
			n += 1
		end
	end
	return n
end

local function refreshTickVisuals()
	for plr, tickBtn in pairs(tickButtons) do
		if tickBtn and tickBtn.Parent then
			if tickedPlayers[plr] then
				tickBtn.Text = "☑"
				tickBtn.BackgroundColor3 = Color3.fromRGB(28, 165, 110)
				tickBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
			else
				tickBtn.Text = "☐"
				tickBtn.BackgroundColor3 = Color3.fromRGB(24, 30, 40)
				tickBtn.TextColor3 = Color3.fromRGB(165, 178, 200)
			end
		end
	end
end

local function rebuildPlayerList()
	for _, child in ipairs(PlayerScroll:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
	table.clear(tickButtons)

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local row = Instance.new("Frame")
			row.Name = plr.Name
			row.Parent = PlayerScroll
			row.Size = UDim2.new(1, 0, 0, 28)
			row.BackgroundColor3 = Color3.fromRGB(18, 23, 32)
			addCorner(row, 6)

			local nameBtn = Instance.new("TextButton")
			nameBtn.Parent = row
			nameBtn.Size = UDim2.new(1, -38, 1, 0)
			nameBtn.Position = UDim2.new(0, 6, 0, 0)
			nameBtn.BackgroundTransparency = 1
			nameBtn.Text = plr.DisplayName .. " (@" .. plr.Name .. ")"
			nameBtn.TextColor3 = Color3.fromRGB(235, 240, 248)
			nameBtn.TextSize = 11
			nameBtn.Font = Enum.Font.GothamBold
			nameBtn.TextXAlignment = Enum.TextXAlignment.Left
			nameBtn.TextTruncate = Enum.TextTruncate.AtEnd

			local tickBtn = Instance.new("TextButton")
			tickBtn.Name = "TickBtn"
			tickBtn.Parent = row
			tickBtn.Size = UDim2.new(0, 26, 0, 22)
			tickBtn.Position = UDim2.new(1, -30, 0.5, -11)
			tickBtn.BackgroundColor3 = Color3.fromRGB(24, 30, 40)
			tickBtn.Text = "☐"
			tickBtn.TextColor3 = Color3.fromRGB(165, 178, 200)
			tickBtn.TextSize = 14
			tickBtn.Font = Enum.Font.GothamBold
			addCorner(tickBtn, 5)

			tickButtons[plr] = tickBtn

			local function toggleTick()
				tickedPlayers[plr] = not tickedPlayers[plr]
				if not tickedPlayers[plr] then
					tickedPlayers[plr] = nil
				end
				refreshTickVisuals()
				InfoBox.Text = "Locked Targets: " .. tostring(countTicked())
			end

			tickBtn.MouseButton1Click:Connect(toggleTick)
			nameBtn.MouseButton1Click:Connect(toggleTick)
		end
	end

	for plr in pairs(tickedPlayers) do
		if plr.Parent ~= Players then
			tickedPlayers[plr] = nil
		end
	end

	refreshTickVisuals()
end

SelectAllBtn.MouseButton1Click:Connect(function()
	table.clear(tickedPlayers)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			tickedPlayers[plr] = true
		end
	end
	refreshTickVisuals()
	InfoBox.Text = "All Targets Locked (" .. tostring(countTicked()) .. ")"
end)

ClearAllBtn.MouseButton1Click:Connect(function()
	table.clear(tickedPlayers)
	cycleCursor = 0
	refreshTickVisuals()
	InfoBox.Text = "Target selection cleared"
end)

ListHeaderBtn.MouseButton1Click:Connect(function()
	listCollapsed = not listCollapsed
	if listCollapsed then
		ListCard.Visible = false
		RightPanel.Size = UDim2.new(1, -20, 0, 226)
		RightPanel.Position = UDim2.new(0, 10, 0, 60)
		ListHeaderBtn.Text = "LIST: HIDDEN"
	else
		ListCard.Visible = true
		RightPanel.Size = UDim2.new(0.46, -12, 0, 226)
		RightPanel.Position = UDim2.new(0.54, 2, 0, 60)
		ListHeaderBtn.Text = "LIST: OPEN"
	end
end)

Players.PlayerAdded:Connect(function()
	task.wait(0.2)
	rebuildPlayerList()
end)

Players.PlayerRemoving:Connect(function(plr)
	tickedPlayers[plr] = nil
	rebuildPlayerList()
end)

rebuildPlayerList()

local function tpBehindSpecificPlayer(targetPlr)
	local char = LocalPlayer.Character
	local myRoot = char and char:FindFirstChild("HumanoidRootPart")
	if not myRoot or not targetPlr then return false end

	local tChar = targetPlr.Character
	local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
	if not tRoot then return false end

	local backDist = getBackDist()
	local behindPos = tRoot.Position - (tRoot.CFrame.LookVector * backDist)

	myRoot.AssemblyLinearVelocity = Vector3.zero
	myRoot.CFrame = CFrame.lookAt(behindPos, tRoot.Position)
	InfoBox.Text = "Behind: " .. targetPlr.Name .. " (" .. countTicked() .. " targets)"
	return true
end

local oneClickBusy = false
OneClickBtn.MouseButton1Click:Connect(function()
	if oneClickBusy then return end
	local targets = getActiveTickedPlayers()
	if #targets == 0 then
		InfoBox.Text = "Pehle kisi player ke side mein ☑ tick karo"
		return
	end

	oneClickBusy = true
	for _, plr in ipairs(targets) do
		tpBehindSpecificPlayer(plr)
		if #targets > 1 then
			task.wait(0.05)
		end
	end
	oneClickBusy = false
end)

local autoBehindEnabled = false

ToggleBtn.MouseButton1Click:Connect(function()
	MainFrame.Visible = not MainFrame.Visible
end)

AutoBehindBtn.MouseButton1Click:Connect(function()
	autoBehindEnabled = not autoBehindEnabled
	if autoBehindEnabled then
		AutoBehindBtn.Text = "AUTO LOOP\n[ ON ]"
		AutoBehindBtn.BackgroundColor3 = Color3.fromRGB(28, 155, 105)

		task.spawn(function()
			local elapsed = 0
			while autoBehindEnabled do
				local dt = RunService.Heartbeat:Wait()
				elapsed += dt
				local spd = getSpeedValue()
				local delayTime = math.max(0.01, 0.25 / (spd * 0.25))
				if elapsed >= delayTime then
					elapsed = 0
					local targets = getActiveTickedPlayers()
					if #targets > 0 then
						cycleCursor = (cycleCursor % #targets) + 1
						tpBehindSpecificPlayer(targets[cycleCursor])
					else
						InfoBox.Text = "Waiting for ☑ ticked targets..."
					end
				end
			end
		end)
	else
		AutoBehindBtn.Text = "AUTO LOOP\n[ OFF ]"
		AutoBehindBtn.BackgroundColor3 = Color3.fromRGB(24, 32, 44)
	end
end)
