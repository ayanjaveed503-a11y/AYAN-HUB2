-- ══════════════════════════════════════════════════════════════════
--  AYANUU HUB  |  PREMIUM CRIMSON RED LOADING SCREEN (v2 - FIXED)
--  Universal Executor Support (Delta, Arceus X, Fluxus, Codex, iOS)
--  Made by AYANUU
-- ══════════════════════════════════════════════════════════════════

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local INTRO_SONG_ID = "rbxassetid://114714620814172"
local INTRO_SONG_NAME = "On The Floor"

local player = Players.LocalPlayer
local playerGui = player:FindFirstChild("PlayerGui") or player:WaitForChild("PlayerGui")

local HUB_ATTR_NAME = "AyanHubLiveUser"
local HUB_TAG_TEXT = "AYANUU HUB • RED"
local MAIN_SCRIPT_URL = "https://raw.githubusercontent.com/ayanjaveed503-a11y/AYAN-HUB2/refs/heads/main/AYANUU%20HUB%20FINAL3.lua"

-- Color Palette (Premium Crimson Red + Obsidian)
local THEME = {
    BgDark       = Color3.fromRGB(9, 5, 7),
    BgCard       = Color3.fromRGB(18, 9, 13),
    BgInput      = Color3.fromRGB(28, 13, 18),
    RedPrimary   = Color3.fromRGB(235, 32, 52),
    RedBright    = Color3.fromRGB(255, 72, 92),
    RedDeep      = Color3.fromRGB(140, 14, 28),
    RedGlow      = Color3.fromRGB(255, 48, 72),
    TextWhite    = Color3.fromRGB(255, 248, 249),
    TextMuted    = Color3.fromRGB(190, 152, 160),
    StrokeSoft   = Color3.fromRGB(95, 26, 36),
    JoinColor    = Color3.fromRGB(255, 78, 98),
    LeaveColor   = Color3.fromRGB(175, 36, 52),
}

-- Universal HttpGet
local function universalHttpGet(url)
    if syn and syn.request then
        return syn.request({Url = url, Method = "GET"}).Body
    elseif fluxus and fluxus.request then
        return fluxus.request({Url = url, Method = "GET"}).Body
    elseif request then
        return request({Url = url, Method = "GET"}).Body
    elseif http_request then
        return http_request({Url = url, Method = "GET"}).Body
    elseif http and http.request then
        return http.request({Url = url, Method = "GET"}).Body
    else
        return game:HttpGet(url)
    end
end

-- Reliable Chat Sender
local function sendChatMessage(msg)
    pcall(function()
        if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
            local channels = TextChatService:FindFirstChild("TextChannels")
            if channels and channels:FindFirstChild("RBXGeneral") then
                channels.RBXGeneral:SendAsync(msg)
            end
        else
            local chatEvents = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
            if chatEvents and chatEvents:FindFirstChild("SayMessageRequest") then
                chatEvents.SayMessageRequest:FireServer(msg, "All")
            end
        end
    end)
end

local function clearTargetProfile()
    _G.TargetPlayerObj = nil
    _G.SelectedTarget = nil
    _G.TargetName = nil
end

-- Helpers
local function addCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = parent
    return c
end

local function addStroke(parent, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness or 1.5
    s.Transparency = transparency or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local function addHoverEffect(btn, normalColor, hoverColor)
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundColor3 = hoverColor
        }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundColor3 = normalColor
        }):Play()
    end)
end

-- Destroy previous GUIs if re-executed
for _, name in ipairs({"AyanHubPersistentGui", "AyanHubIntroGui", "AyanHubSkipGui"}) do
    local old = playerGui:FindFirstChild(name)
    if old then old:Destroy() end
end

local persistentGui = Instance.new("ScreenGui")
persistentGui.Name = "AyanHubPersistentGui"
persistentGui.ResetOnSpawn = false
persistentGui.IgnoreGuiInset = true
persistentGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
persistentGui.DisplayOrder = 200
persistentGui.Parent = playerGui

local introGui = Instance.new("ScreenGui")
introGui.Name = "AyanHubIntroGui"
introGui.ResetOnSpawn = false
introGui.IgnoreGuiInset = true
introGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
introGui.DisplayOrder = 130
introGui.Parent = playerGui

local skipGui = Instance.new("ScreenGui")
skipGui.Name = "AyanHubSkipGui"
skipGui.ResetOnSpawn = false
skipGui.IgnoreGuiInset = true
skipGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
skipGui.DisplayOrder = 999999
skipGui.Parent = playerGui

-- Intro Audio Controller (On The Floor)
local introSound = Instance.new("Sound")
introSound.Name = "AyanHubIntroSong"
introSound.SoundId = INTRO_SONG_ID
introSound.Looped = true
introSound.Volume = 0.65
introSound.Parent = SoundService

local songAutoEnabled = true
local updateSongControlsUI

local function playIntroSong()
    songAutoEnabled = true
    pcall(function()
        if introSound.SoundId ~= INTRO_SONG_ID then
            introSound.SoundId = INTRO_SONG_ID
        end
        if not introSound.IsPlaying then
            introSound:Play()
        end
    end)
    if updateSongControlsUI then pcall(updateSongControlsUI) end
end

local function stopIntroSong()
    songAutoEnabled = false
    pcall(function()
        if introSound.IsPlaying then
            introSound:Stop()
        end
    end)
    if updateSongControlsUI then pcall(updateSongControlsUI) end
end

-- State Variables
local selectedGender = "Boy"
local enteredName = "USER"
local enteredGang1 = ""
local enteredGang2 = ""
local targetName = "NONE"
local isSkippingIntro = false
local hasLoadedMainHub = false
local tagsEnabled = true
local targetNotifyEnabled = true
local friendNotifyEnabled = true
local autoAllTickEnabled = false -- Fixed: don't auto-tick everyone as TARGET so FRIEND notifications work cleanly
local selectedTargetSet = {} -- map of UserId -> true/false (explicitly ticked targets)
local playerJoinTimes = {} -- map of UserId -> os.time()
local hiddenPlayerSet = {} -- map of UserId -> true/false (ticked for local hide)
local hiddenPlayerCache = {} -- map of UserId -> cache

for _, plr in ipairs(Players:GetPlayers()) do
    playerJoinTimes[plr.UserId] = os.time()
end

-- Forward declaration for UI list refresh
local refreshNotifyList

-- ══════════════════════════════════════════════════════════════════
--  BOTTOM-CENTER THICK COMPACT NOTIFICATION (PLAYER PHOTO + NAME + JOIN/LEAVE)
-- ══════════════════════════════════════════════════════════════════
local notifyCard = Instance.new("Frame")
notifyCard.Name = "BottomCenterNotifyCard"
notifyCard.Size = UDim2.new(0, 290, 0, 66)
notifyCard.AnchorPoint = Vector2.new(0.5, 1)
notifyCard.Position = UDim2.new(0.5, 0, 1, 95)
notifyCard.BackgroundColor3 = Color3.fromRGB(16, 11, 14)
notifyCard.BackgroundTransparency = 0.05
notifyCard.BorderSizePixel = 0
notifyCard.ClipsDescendants = true
notifyCard.ZIndex = 110
notifyCard.Parent = persistentGui
addCorner(notifyCard, 18)
local notifyStroke = addStroke(notifyCard, THEME.RedBright, 1.8, 0.12)

local notifyAvatarHolder = Instance.new("Frame")
notifyAvatarHolder.Size = UDim2.new(0, 44, 0, 44)
notifyAvatarHolder.Position = UDim2.new(0, 10, 0.5, -3)
notifyAvatarHolder.AnchorPoint = Vector2.new(0, 0.5)
notifyAvatarHolder.BackgroundColor3 = THEME.BgInput
notifyAvatarHolder.BorderSizePixel = 0
notifyAvatarHolder.ZIndex = 111
notifyAvatarHolder.Parent = notifyCard
addCorner(notifyAvatarHolder, 99)
local notifyAvatarStroke = addStroke(notifyAvatarHolder, THEME.RedBright, 1.8, 0.05)

local notifyAvatarImg = Instance.new("ImageLabel")
notifyAvatarImg.Size = UDim2.new(1, 0, 1, 0)
notifyAvatarImg.BackgroundTransparency = 1
notifyAvatarImg.Image = ""
notifyAvatarImg.ZIndex = 112
notifyAvatarImg.Parent = notifyAvatarHolder
addCorner(notifyAvatarImg, 99)

local notifyTitle = Instance.new("TextLabel")
notifyTitle.Size = UDim2.new(1, -72, 0, 22)
notifyTitle.Position = UDim2.new(0, 62, 0, 9)
notifyTitle.BackgroundTransparency = 1
notifyTitle.Text = ""
notifyTitle.TextColor3 = THEME.TextWhite
notifyTitle.TextSize = 14
notifyTitle.TextXAlignment = Enum.TextXAlignment.Left
notifyTitle.TextTruncate = Enum.TextTruncate.AtEnd
notifyTitle.Font = Enum.Font.GothamBlack
notifyTitle.ZIndex = 111
notifyTitle.Parent = notifyCard

local notifySub = Instance.new("TextLabel")
notifySub.Size = UDim2.new(1, -72, 0, 18)
notifySub.Position = UDim2.new(0, 62, 0, 31)
notifySub.BackgroundTransparency = 1
notifySub.Text = ""
notifySub.TextColor3 = THEME.TextMuted
notifySub.TextSize = 12
notifySub.TextXAlignment = Enum.TextXAlignment.Left
notifySub.TextTruncate = Enum.TextTruncate.AtEnd
notifySub.Font = Enum.Font.GothamBold
notifySub.ZIndex = 111
notifySub.Parent = notifyCard

local notifyBarBg = Instance.new("Frame")
notifyBarBg.Size = UDim2.new(1, -24, 0, 3.5)
notifyBarBg.Position = UDim2.new(0, 12, 1, -7)
notifyBarBg.BackgroundColor3 = Color3.fromRGB(45, 20, 27)
notifyBarBg.BorderSizePixel = 0
notifyBarBg.ZIndex = 111
notifyBarBg.Parent = notifyCard
addCorner(notifyBarBg, 99)

local notifyBarFill = Instance.new("Frame")
notifyBarFill.Size = UDim2.new(1, 0, 1, 0)
notifyBarFill.BackgroundColor3 = THEME.RedBright
notifyBarFill.BorderSizePixel = 0
notifyBarFill.ZIndex = 112
notifyBarFill.Parent = notifyBarBg
addCorner(notifyBarFill, 99)

local notifyQueue = {}
local isShowingNotify = false

local function runNotifyQueue()
    if isShowingNotify or #notifyQueue == 0 then return end
    if not persistentGui or not persistentGui.Parent then return end
    isShowingNotify = true

    local item = table.remove(notifyQueue, 1)
    local accentColor = item.isJoin and THEME.RedBright or Color3.fromRGB(190, 44, 62)

    notifyTitle.Text = item.title or (item.playerName or "PLAYER")
    notifySub.Text = (item.playerName or "") .. (item.isJoin and " • Joined" or " • Left")
    notifySub.TextColor3 = accentColor
    notifyStroke.Color = accentColor
    notifyAvatarStroke.Color = accentColor
    notifyBarFill.BackgroundColor3 = accentColor
    notifyBarFill.Size = UDim2.new(1, 0, 1, 0)
    notifyAvatarImg.Image = ""

    if item.userId then
        task.spawn(function()
            local ok, content = pcall(function()
                return Players:GetUserThumbnailAsync(item.userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
            end)
            if ok and content and notifyAvatarImg.Parent then
                notifyAvatarImg.Image = content
            end
        end)
    end

    local slideIn = TweenService:Create(notifyCard, TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, 0, 1, -26)
    })
    slideIn:Play()
    slideIn.Completed:Wait()

    local barDrain = TweenService:Create(notifyBarFill, TweenInfo.new(3.6, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 0, 1, 0)
    })
    barDrain:Play()
    barDrain.Completed:Wait()
    task.wait(0.65)

    local slideOut = TweenService:Create(notifyCard, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        Position = UDim2.new(0.5, 0, 1, 95)
    })
    slideOut:Play()
    slideOut.Completed:Wait()
    task.wait(0.25)

    isShowingNotify = false
    runNotifyQueue()
end

local function showCenterNotify(titleText, detailText, isJoin, userId, playerName)
    table.insert(notifyQueue, {
        title = titleText,
        detail = detailText,
        isJoin = isJoin,
        userId = userId,
        playerName = playerName or detailText
    })
    task.spawn(runNotifyQueue)
end

-- ══════════════════════════════════════════════════════════════════
--  LIVE HUB USER TAGS (RED NEON PILL)
-- ══════════════════════════════════════════════════════════════════
local function removePlayerTag(targetPlr)
    if targetPlr.Character then
        local head = targetPlr.Character:FindFirstChild("Head")
        if head then
            local existing = head:FindFirstChild("AyanHubLiveTag")
            if existing then existing:Destroy() end
        end
    end
end

local function applyPlayerTag(targetPlr)
    if not tagsEnabled or not targetPlr:GetAttribute(HUB_ATTR_NAME) then
        removePlayerTag(targetPlr)
        return
    end
    local character = targetPlr.Character
    if not character then return end
    local head = character:FindFirstChild("Head")
    if not head then return end

    removePlayerTag(targetPlr)

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "AyanHubLiveTag"
    billboard.Adornee = head
    billboard.Size = UDim2.new(0, 235, 0, 58)
    billboard.StudsOffset = Vector3.new(0, 2.75, 0)
    billboard.AlwaysOnTop = true
    billboard.MaxDistance = 120
    billboard.Parent = head

    local pill = Instance.new("Frame")
    pill.Name = "TagPill"
    pill.Size = UDim2.new(1, 0, 1, 0)
    pill.BackgroundColor3 = THEME.BgDark
    pill.BackgroundTransparency = 0.08
    pill.BorderSizePixel = 0
    pill.Parent = billboard
    addCorner(pill, 99)

    local stroke = addStroke(pill, THEME.RedPrimary, 2.2, 0)
    local grad = Instance.new("UIGradient")
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, THEME.RedDeep),
        ColorSequenceKeypoint.new(0.5, THEME.RedBright),
        ColorSequenceKeypoint.new(1, THEME.RedDeep),
    })
    grad.Parent = stroke

    local avatarHolder = Instance.new("Frame")
    avatarHolder.Size = UDim2.new(0, 42, 0, 42)
    avatarHolder.Position = UDim2.new(0, 8, 0.5, -21)
    avatarHolder.BackgroundColor3 = THEME.BgInput
    avatarHolder.BorderSizePixel = 0
    avatarHolder.Parent = pill
    addCorner(avatarHolder, 99)
    addStroke(avatarHolder, THEME.RedBright, 1.5, 0)

    local avatarImg = Instance.new("ImageLabel")
    avatarImg.Size = UDim2.new(1, 0, 1, 0)
    avatarImg.BackgroundTransparency = 1
    avatarImg.Parent = avatarHolder
    addCorner(avatarImg, 99)

    task.spawn(function()
        local ok, content = pcall(function()
            return Players:GetUserThumbnailAsync(targetPlr.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
        end)
        if ok and content and avatarImg.Parent then
            avatarImg.Image = content
        end
    end)

    local nameLbl = Instance.new("TextLabel")
    nameLbl.Size = UDim2.new(1, -62, 0, 22)
    nameLbl.Position = UDim2.new(0, 56, 0, 8)
    nameLbl.BackgroundTransparency = 1
    nameLbl.Text = string.upper(targetPlr.Name)
    nameLbl.TextColor3 = THEME.TextWhite
    nameLbl.TextSize = 15
    nameLbl.TextXAlignment = Enum.TextXAlignment.Left
    nameLbl.Font = Enum.Font.GothamBlack
    nameLbl.Parent = pill

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -62, 0, 18)
    subLbl.Position = UDim2.new(0, 56, 0, 29)
    subLbl.BackgroundTransparency = 1
    subLbl.Text = HUB_TAG_TEXT
    subLbl.TextColor3 = THEME.RedBright
    subLbl.TextSize = 12
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.Font = Enum.Font.GothamBold
    subLbl.Parent = pill
end

local function refreshAllLiveUserTags()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr:GetAttribute(HUB_ATTR_NAME) then
            applyPlayerTag(plr)
        else
            removePlayerTag(plr)
        end
    end
end

local function markLocalPlayerAsLiveUser()
    player:SetAttribute(HUB_ATTR_NAME, true)
    refreshAllLiveUserTags()
end

local function hookPlayerTag(plr)
    plr:GetAttributeChangedSignal(HUB_ATTR_NAME):Connect(function()
        if plr:GetAttribute(HUB_ATTR_NAME) then
            applyPlayerTag(plr)
        else
            removePlayerTag(plr)
        end
    end)
    plr.CharacterAdded:Connect(function()
        task.wait(0.25)
        if plr:GetAttribute(HUB_ATTR_NAME) then
            applyPlayerTag(plr)
        end
    end)
    if plr:GetAttribute(HUB_ATTR_NAME) and plr.Character then
        applyPlayerTag(plr)
    end
end

for _, plr in ipairs(Players:GetPlayers()) do
    hookPlayerTag(plr)
end

-- Friend & Target detection helpers
local function isFriendSafe(plr)
    if not plr or plr == player then return false end
    local ok, res = pcall(function()
        return player:IsFriendsWith(plr.UserId)
    end)
    return ok and res == true
end

local function isTargetPlayer(plr)
    if not plr then return false end
    if selectedTargetSet[plr.UserId] == true then
        return true
    end
    if targetName and targetName ~= "" and string.upper(targetName) ~= "NONE" then
        local q = string.lower(targetName)
        if string.find(string.lower(plr.Name), q, 1, true) or string.find(string.lower(plr.DisplayName), q, 1, true) then
            return true
        end
    end
    return false
end

local function syncTargetNameToSet()
    if not targetName or targetName == "" or string.upper(targetName) == "NONE" then return end
    for _, plr in ipairs(Players:GetPlayers()) do
        if isTargetPlayer(plr) then
            selectedTargetSet[plr.UserId] = true
        end
    end
end

local function shouldNotifyPlayer(plr)
    local isTarget = targetNotifyEnabled and isTargetPlayer(plr)
    local isFriend = friendNotifyEnabled and isFriendSafe(plr)

    if isTarget and isFriend then
        return true, "TARGET & FRIEND"
    elseif isTarget then
        return true, "TARGET"
    elseif isFriend then
        return true, "FRIEND"
    end
    return false, nil
end

-- Local Hide helpers (defined before PlayerAdded hook)
local function setCharacterLocallyHidden(plr, shouldHide)
    if plr == player then return end
    local char = plr.Character
    if not char then return end

    if shouldHide then
        if not hiddenPlayerCache[plr.UserId] then
            hiddenPlayerCache[plr.UserId] = {
                originalParent = char.Parent,
                parts = {}
            }
            for _, obj in ipairs(char:GetDescendants()) do
                if obj:IsA("BasePart") then
                    table.insert(hiddenPlayerCache[plr.UserId].parts, {
                        part = obj,
                        transparency = obj.LocalTransparencyModifier,
                        canCollide = obj.CanCollide
                    })
                    pcall(function()
                        obj.LocalTransparencyModifier = 1
                        obj.CanCollide = false
                        obj.AssemblyLinearVelocity = Vector3.zero
                        obj.AssemblyAngularVelocity = Vector3.zero
                    end)
                elseif obj:IsA("Decal") or obj:IsA("Texture") then
                    pcall(function() obj.Transparency = 1 end)
                elseif obj:IsA("BillboardGui") or obj:IsA("SurfaceGui") then
                    pcall(function() obj.Enabled = false end)
                end
            end
        end
        pcall(function()
            char.Parent = nil
        end)
    else
        local cache = hiddenPlayerCache[plr.UserId]
        if cache then
            pcall(function()
                if char.Parent == nil then
                    char.Parent = cache.originalParent or workspace
                end
                for _, entry in ipairs(cache.parts) do
                    if entry.part and entry.part.Parent then
                        entry.part.LocalTransparencyModifier = 0
                        entry.part.CanCollide = entry.canCollide
                    end
                end
            end)
            for _, obj in ipairs(char:GetDescendants()) do
                if obj:IsA("Decal") or obj:IsA("Texture") then
                    pcall(function() obj.Transparency = 0 end)
                elseif obj:IsA("BillboardGui") or obj:IsA("SurfaceGui") then
                    pcall(function() obj.Enabled = true end)
                end
            end
            hiddenPlayerCache[plr.UserId] = nil
        end
    end
end

local function hookHiddenPlayerCharacter(plr)
    if plr == player then return end
    plr.CharacterAdded:Connect(function()
        task.wait(0.15)
        if hiddenPlayerSet[plr.UserId] then
            setCharacterLocallyHidden(plr, true)
        end
    end)
    if hiddenPlayerSet[plr.UserId] and plr.Character then
        setCharacterLocallyHidden(plr, true)
    end
end

for _, plr in ipairs(Players:GetPlayers()) do
    hookHiddenPlayerCharacter(plr)
end

Players.PlayerAdded:Connect(function(plr)
    playerJoinTimes[plr.UserId] = os.time()
    if autoAllTickEnabled then
        selectedTargetSet[plr.UserId] = true
    elseif isTargetPlayer(plr) then
        selectedTargetSet[plr.UserId] = true
    end
    hookPlayerTag(plr)
    hookHiddenPlayerCharacter(plr)

    local doNotify, tag = shouldNotifyPlayer(plr)
    if doNotify then
        local title = (tag == "TARGET & FRIEND") and "TARGET & FRIEND JOINED"
            or (tag == "TARGET") and "TARGET JOINED"
            or "FRIEND JOINED"
        showCenterNotify(title, plr.DisplayName .. " (@" .. plr.Name .. ")", true, plr.UserId, plr.DisplayName)
    end
    if refreshNotifyList then
        pcall(refreshNotifyList)
    end
end)

Players.PlayerRemoving:Connect(function(plr)
    local doNotify, tag = shouldNotifyPlayer(plr)
    if doNotify then
        local title = (tag == "TARGET & FRIEND") and "TARGET & FRIEND LEFT"
            or (tag == "TARGET") and "TARGET LEFT"
            or "FRIEND LEFT"
        showCenterNotify(title, plr.DisplayName .. " (@" .. plr.Name .. ")", false, plr.UserId, plr.DisplayName)
    end
    playerJoinTimes[plr.UserId] = nil
    if _G.TargetPlayerObj == plr then
        clearTargetProfile()
    end
    if refreshNotifyList then
        pcall(refreshNotifyList)
    end
end)

RunService.Heartbeat:Connect(function()
    for userId, isHidden in pairs(hiddenPlayerSet) do
        if isHidden then
            local plr = Players:GetPlayerByUserId(userId)
            if plr and plr.Character then
                setCharacterLocallyHidden(plr, true)
            end
        end
    end
end)

-- ══════════════════════════════════════════════════════════════════
--  TOP CONTROLS (NOTIFICATION PANEL BUTTON + SKIP INTRO)
-- ══════════════════════════════════════════════════════════════════
local notifyBtn = Instance.new("TextButton")
notifyBtn.Name = "NotificationMenuButton"
notifyBtn.Size = UDim2.new(0, 148, 0, 36)
notifyBtn.Position = UDim2.new(1, -162, 0, 14)
notifyBtn.BackgroundColor3 = THEME.BgCard
notifyBtn.BackgroundTransparency = 0.08
notifyBtn.Text = "🔔 NOTIFICATIONS"
notifyBtn.TextColor3 = THEME.TextWhite
notifyBtn.TextSize = 12
notifyBtn.Font = Enum.Font.GothamBold
notifyBtn.ZIndex = 95
notifyBtn.Parent = persistentGui
addCorner(notifyBtn, 10)
addStroke(notifyBtn, THEME.RedPrimary, 1.5, 0.1)
addHoverEffect(notifyBtn, THEME.BgCard, THEME.RedDeep)

local notifyPanel = Instance.new("Frame")
notifyPanel.Name = "NotificationPanel"
notifyPanel.Size = UDim2.new(0, 336, 0, 415)
notifyPanel.Position = UDim2.new(1, -350, 0, 58)
notifyPanel.BackgroundColor3 = THEME.BgCard
notifyPanel.BackgroundTransparency = 0.04
notifyPanel.BorderSizePixel = 0
notifyPanel.Visible = false
notifyPanel.ZIndex = 120
notifyPanel.Parent = persistentGui
addCorner(notifyPanel, 14)
addStroke(notifyPanel, THEME.RedPrimary, 1.8, 0.08)

local notifyPanelMode = "NOTIFY"

local npTitle = Instance.new("TextLabel")
npTitle.Size = UDim2.new(1, -24, 0, 26)
npTitle.Position = UDim2.new(0, 12, 0, 10)
npTitle.BackgroundTransparency = 1
npTitle.Text = "NOTIFICATION SETTINGS"
npTitle.TextColor3 = THEME.TextWhite
npTitle.TextSize = 14
npTitle.TextXAlignment = Enum.TextXAlignment.Left
npTitle.Font = Enum.Font.GothamBlack
npTitle.ZIndex = 121
npTitle.Parent = notifyPanel

local toggleRow = Instance.new("Frame")
toggleRow.Size = UDim2.new(1, -24, 0, 30)
toggleRow.Position = UDim2.new(0, 12, 0, 40)
toggleRow.BackgroundTransparency = 1
toggleRow.ZIndex = 121
toggleRow.Parent = notifyPanel

local targetToggleBtn = Instance.new("TextButton")
targetToggleBtn.Size = UDim2.new(0.19, 0, 1, 0)
targetToggleBtn.Position = UDim2.new(0, 0, 0, 0)
targetToggleBtn.BackgroundColor3 = THEME.RedPrimary
targetToggleBtn.Text = "TARGET"
targetToggleBtn.TextColor3 = THEME.TextWhite
targetToggleBtn.TextSize = 8
targetToggleBtn.Font = Enum.Font.GothamBold
targetToggleBtn.ZIndex = 122
targetToggleBtn.Parent = toggleRow
addCorner(targetToggleBtn, 7)

local friendToggleBtn = Instance.new("TextButton")
friendToggleBtn.Size = UDim2.new(0.19, 0, 1, 0)
friendToggleBtn.Position = UDim2.new(0.20, 0, 0, 0)
friendToggleBtn.BackgroundColor3 = THEME.RedPrimary
friendToggleBtn.Text = "FRIEND"
friendToggleBtn.TextColor3 = THEME.TextWhite
friendToggleBtn.TextSize = 8
friendToggleBtn.Font = Enum.Font.GothamBold
friendToggleBtn.ZIndex = 122
friendToggleBtn.Parent = toggleRow
addCorner(friendToggleBtn, 7)

local tagsPanelBtn = Instance.new("TextButton")
tagsPanelBtn.Size = UDim2.new(0.175, 0, 1, 0)
tagsPanelBtn.Position = UDim2.new(0.40, 0, 0, 0)
tagsPanelBtn.BackgroundColor3 = THEME.RedPrimary
tagsPanelBtn.Text = "TAGS"
tagsPanelBtn.TextColor3 = THEME.TextWhite
tagsPanelBtn.TextSize = 8
tagsPanelBtn.Font = Enum.Font.GothamBold
tagsPanelBtn.ZIndex = 122
tagsPanelBtn.Parent = toggleRow
addCorner(tagsPanelBtn, 7)

local modeDivider = Instance.new("Frame")
modeDivider.Size = UDim2.new(0, 2, 0.72, 0)
modeDivider.Position = UDim2.new(0.585, 0, 0.14, 0)
modeDivider.BackgroundColor3 = THEME.RedBright
modeDivider.BackgroundTransparency = 0.3
modeDivider.BorderSizePixel = 0
modeDivider.ZIndex = 122
modeDivider.Parent = toggleRow

local removeModeBtn = Instance.new("TextButton")
removeModeBtn.Size = UDim2.new(0.205, 0, 1, 0)
removeModeBtn.Position = UDim2.new(0.60, 0, 0, 0)
removeModeBtn.BackgroundColor3 = Color3.fromRGB(48, 12, 20)
removeModeBtn.Text = "REMOVE"
removeModeBtn.TextColor3 = THEME.RedBright
removeModeBtn.TextSize = 8
removeModeBtn.Font = Enum.Font.GothamBlack
removeModeBtn.ZIndex = 122
removeModeBtn.Parent = toggleRow
addCorner(removeModeBtn, 7)
addStroke(removeModeBtn, THEME.RedBright, 1.4, 0.15)

local songModeBtn = Instance.new("TextButton")
songModeBtn.Size = UDim2.new(0.18, 0, 1, 0)
songModeBtn.Position = UDim2.new(0.82, 0, 0, 0)
songModeBtn.BackgroundColor3 = Color3.fromRGB(48, 12, 20)
songModeBtn.Text = "SONG"
songModeBtn.TextColor3 = THEME.RedBright
songModeBtn.TextSize = 8
songModeBtn.Font = Enum.Font.GothamBlack
songModeBtn.ZIndex = 122
songModeBtn.Parent = toggleRow
addCorner(songModeBtn, 7)
addStroke(songModeBtn, THEME.RedBright, 1.4, 0.15)

local autoTickRow = Instance.new("Frame")
autoTickRow.Size = UDim2.new(1, -24, 0, 28)
autoTickRow.Position = UDim2.new(0, 12, 0, 76)
autoTickRow.BackgroundTransparency = 1
autoTickRow.ZIndex = 121
autoTickRow.Parent = notifyPanel

local autoAllTickBtn = Instance.new("TextButton")
autoAllTickBtn.Size = UDim2.new(1, 0, 1, 0)
autoAllTickBtn.BackgroundColor3 = THEME.BgInput
autoAllTickBtn.Text = "AUTO ALL TICK: OFF"
autoAllTickBtn.TextColor3 = THEME.TextMuted
autoAllTickBtn.TextSize = 11
autoAllTickBtn.Font = Enum.Font.GothamBold
autoAllTickBtn.ZIndex = 122
autoAllTickBtn.Parent = autoTickRow
addCorner(autoAllTickBtn, 8)

local searchBox = Instance.new("TextBox")
searchBox.Size = UDim2.new(1, -24, 0, 30)
searchBox.Position = UDim2.new(0, 12, 0, 76)
searchBox.BackgroundColor3 = THEME.BgInput
searchBox.PlaceholderText = "Search player name..."
searchBox.PlaceholderColor3 = THEME.TextMuted
searchBox.Text = ""
searchBox.TextColor3 = THEME.TextWhite
searchBox.TextSize = 12
searchBox.Font = Enum.Font.Gotham
searchBox.ClearTextOnFocus = false
searchBox.Visible = false
searchBox.ZIndex = 122
searchBox.Parent = notifyPanel
addCorner(searchBox, 8)
addStroke(searchBox, THEME.StrokeSoft, 1.2, 0.15)

local colLabel = Instance.new("TextLabel")
colLabel.Size = UDim2.new(1, -24, 0, 18)
colLabel.Position = UDim2.new(0, 12, 0, 111)
colLabel.BackgroundTransparency = 1
colLabel.Text = "PLAYER LIST   •   TIME   •   TICK"
colLabel.TextColor3 = THEME.TextMuted
colLabel.TextSize = 10
colLabel.TextXAlignment = Enum.TextXAlignment.Left
colLabel.Font = Enum.Font.GothamBold
colLabel.ZIndex = 121
colLabel.Parent = notifyPanel

local playerScroll = Instance.new("ScrollingFrame")
playerScroll.Size = UDim2.new(1, -24, 1, -143)
playerScroll.Position = UDim2.new(0, 12, 0, 131)
playerScroll.BackgroundColor3 = THEME.BgDark
playerScroll.BackgroundTransparency = 0.25
playerScroll.BorderSizePixel = 0
playerScroll.ScrollBarThickness = 4
playerScroll.ScrollBarImageColor3 = THEME.RedPrimary
playerScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
playerScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
playerScroll.ZIndex = 121
playerScroll.Parent = notifyPanel
addCorner(playerScroll, 10)
addStroke(playerScroll, THEME.StrokeSoft, 1, 0.2)

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 6)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = playerScroll

local listPadding = Instance.new("UIPadding")
listPadding.PaddingTop = UDim.new(0, 6)
listPadding.PaddingBottom = UDim.new(0, 6)
listPadding.PaddingLeft = UDim.new(0, 6)
listPadding.PaddingRight = UDim.new(0, 6)
listPadding.Parent = playerScroll

local function formatElapsed(sec)
    local s = math.max(0, math.floor(sec))
    local m = math.floor(s / 60)
    local rem = s % 60
    if m >= 60 then
        local h = math.floor(m / 60)
        return string.format("%dh %dm", h, m % 60)
    end
    return string.format("%02d:%02d", m, rem)
end

-- Song Card inside Notification Panel (beside REMOVE PLR)
local songCard = Instance.new("Frame")
songCard.Name = "SongPlayerCard"
songCard.Size = UDim2.new(1, -24, 0, 124)
songCard.Position = UDim2.new(0, 12, 0, 82)
songCard.BackgroundColor3 = THEME.BgInput
songCard.BorderSizePixel = 0
songCard.Visible = false
songCard.ZIndex = 122
songCard.Parent = notifyPanel
addCorner(songCard, 12)
addStroke(songCard, THEME.RedBright, 1.5, 0.15)

local songNameLbl = Instance.new("TextLabel")
songNameLbl.Size = UDim2.new(1, -20, 0, 26)
songNameLbl.Position = UDim2.new(0, 10, 0, 10)
songNameLbl.BackgroundTransparency = 1
songNameLbl.Text = "🎵  " .. INTRO_SONG_NAME
songNameLbl.TextColor3 = THEME.TextWhite
songNameLbl.TextSize = 15
songNameLbl.TextXAlignment = Enum.TextXAlignment.Left
songNameLbl.Font = Enum.Font.GothamBlack
songNameLbl.ZIndex = 123
songNameLbl.Parent = songCard

local songStatusLbl = Instance.new("TextLabel")
songStatusLbl.Size = UDim2.new(1, -20, 0, 18)
songStatusLbl.Position = UDim2.new(0, 10, 0, 36)
songStatusLbl.BackgroundTransparency = 1
songStatusLbl.Text = "CRIMSON AUDIO  •  Playing"
songStatusLbl.TextColor3 = THEME.RedBright
songStatusLbl.TextSize = 11
songStatusLbl.TextXAlignment = Enum.TextXAlignment.Left
songStatusLbl.Font = Enum.Font.GothamBold
songStatusLbl.ZIndex = 123
songNameLbl.Parent = songCard
songStatusLbl.Parent = songCard

local playSongBtn = Instance.new("TextButton")
playSongBtn.Size = UDim2.new(0.47, 0, 0, 42)
playSongBtn.Position = UDim2.new(0, 10, 0, 68)
playSongBtn.BackgroundColor3 = THEME.RedPrimary
playSongBtn.Text = "▶  PLAY"
playSongBtn.TextColor3 = THEME.TextWhite
playSongBtn.TextSize = 13
playSongBtn.Font = Enum.Font.GothamBlack
playSongBtn.ZIndex = 123
playSongBtn.Parent = songCard
addCorner(playSongBtn, 10)

local stopSongBtn = Instance.new("TextButton")
stopSongBtn.Size = UDim2.new(0.47, 0, 0, 42)
stopSongBtn.Position = UDim2.new(0.51, 0, 0, 68)
stopSongBtn.BackgroundColor3 = THEME.BgCard
stopSongBtn.Text = "⏹  STOP"
stopSongBtn.TextColor3 = THEME.RedBright
stopSongBtn.TextSize = 13
stopSongBtn.Font = Enum.Font.GothamBlack
stopSongBtn.ZIndex = 123
stopSongBtn.Parent = songCard
addCorner(stopSongBtn, 10)
addStroke(stopSongBtn, THEME.RedBright, 1.4, 0.15)

updateSongControlsUI = function()
    local playing = introSound and introSound.IsPlaying
    songStatusLbl.Text = "CRIMSON AUDIO  •  " .. (playing and "Playing" or "Stopped")
    if playing then
        playSongBtn.BackgroundColor3 = THEME.RedPrimary
        playSongBtn.TextColor3 = THEME.TextWhite
        stopSongBtn.BackgroundColor3 = THEME.BgCard
        stopSongBtn.TextColor3 = THEME.RedBright
    else
        playSongBtn.BackgroundColor3 = THEME.BgCard
        playSongBtn.TextColor3 = THEME.TextMuted
        stopSongBtn.BackgroundColor3 = THEME.RedDeep
        stopSongBtn.TextColor3 = THEME.TextWhite
    end
end

playSongBtn.MouseButton1Click:Connect(function()
    playIntroSong()
end)

stopSongBtn.MouseButton1Click:Connect(function()
    stopIntroSong()
end)

local function applyPanelModeUI()
    if notifyPanelMode == "REMOVE" then
        npTitle.Text = "REMOVE PLAYER (LOCAL HIDE)"
        removeModeBtn.BackgroundColor3 = THEME.RedPrimary
        removeModeBtn.TextColor3 = THEME.TextWhite
        songModeBtn.BackgroundColor3 = Color3.fromRGB(48, 12, 20)
        songModeBtn.TextColor3 = THEME.RedBright
        songCard.Visible = false
        autoTickRow.Visible = false
        searchBox.Visible = true
        colLabel.Visible = true
        playerScroll.Visible = true
        colLabel.Position = UDim2.new(0, 12, 0, 111)
        playerScroll.Position = UDim2.new(0, 12, 0, 131)
        playerScroll.Size = UDim2.new(1, -24, 1, -143)
        colLabel.Text = "PLAYER LIST   •   TICK (HIDE / FLING BLOCK)"
    elseif notifyPanelMode == "SONG" then
        npTitle.Text = "SONG PLAYER"
        songModeBtn.BackgroundColor3 = THEME.RedPrimary
        songModeBtn.TextColor3 = THEME.TextWhite
        removeModeBtn.BackgroundColor3 = Color3.fromRGB(48, 12, 20)
        removeModeBtn.TextColor3 = THEME.RedBright
        songCard.Visible = true
        autoTickRow.Visible = false
        searchBox.Visible = false
        colLabel.Visible = false
        playerScroll.Visible = false
        updateSongControlsUI()
    else
        npTitle.Text = "NOTIFICATION SETTINGS"
        removeModeBtn.BackgroundColor3 = Color3.fromRGB(48, 12, 20)
        removeModeBtn.TextColor3 = THEME.RedBright
        songModeBtn.BackgroundColor3 = Color3.fromRGB(48, 12, 20)
        songModeBtn.TextColor3 = THEME.RedBright
        songCard.Visible = false
        autoTickRow.Visible = true
        searchBox.Visible = false
        colLabel.Visible = true
        playerScroll.Visible = true
        colLabel.Position = UDim2.new(0, 12, 0, 111)
        playerScroll.Position = UDim2.new(0, 12, 0, 131)
        playerScroll.Size = UDim2.new(1, -24, 1, -143)
        colLabel.Text = "PLAYER LIST   •   TIME   •   TICK"
    end
end

refreshNotifyList = function()
    if not playerScroll or not playerScroll.Parent then return end
    for _, ch in ipairs(playerScroll:GetChildren()) do
        if ch:IsA("Frame") then ch:Destroy() end
    end

    local isRemoveMode = (notifyPanelMode == "REMOVE")
    local q = string.lower(searchBox.Text or "")
    local now = os.time()

    for _, plr in ipairs(Players:GetPlayers()) do
        local include = true
        if isRemoveMode then
            if plr == player then
                include = false
            elseif q ~= "" then
                local hay = string.lower(plr.DisplayName .. " " .. plr.Name)
                include = string.find(hay, q, 1, true) ~= nil
            end
        end

        if include then
            local activeTick = false
            if isRemoveMode then
                activeTick = (hiddenPlayerSet[plr.UserId] == true)
            else
                activeTick = isTargetPlayer(plr)
            end

            local row = Instance.new("Frame")
            row.Name = (isRemoveMode and "RemRow_" or "PlrRow_") .. tostring(plr.UserId)
            row.Size = UDim2.new(1, -2, 0, 46)
            row.BackgroundColor3 = THEME.BgInput
            row.BorderSizePixel = 0
            row.ZIndex = 122
            row.Parent = playerScroll
            addCorner(row, 8)
            addStroke(row, activeTick and THEME.RedBright or THEME.StrokeSoft, 1, 0.35)

            local av = Instance.new("ImageLabel")
            av.Size = UDim2.new(0, 32, 0, 32)
            av.Position = UDim2.new(0, 7, 0.5, -16)
            av.BackgroundColor3 = THEME.BgCard
            av.BorderSizePixel = 0
            av.ZIndex = 123
            av.Parent = row
            addCorner(av, 99)

            task.spawn(function()
                local ok, thumb = pcall(function()
                    return Players:GetUserThumbnailAsync(plr.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
                end)
                if ok and thumb and av.Parent then
                    av.Image = thumb
                end
            end)

            local rightOffset = isRemoveMode and -78 or -135
            local tagSuffix = (not isRemoveMode and isFriendSafe(plr)) and " [FRIEND]" or ""
            local nameLbl = Instance.new("TextLabel")
            nameLbl.Size = UDim2.new(1, rightOffset, 0, 18)
            nameLbl.Position = UDim2.new(0, 46, 0, 6)
            nameLbl.BackgroundTransparency = 1
            nameLbl.Text = plr.DisplayName .. tagSuffix
            nameLbl.TextColor3 = THEME.TextWhite
            nameLbl.TextSize = 12
            nameLbl.TextXAlignment = Enum.TextXAlignment.Left
            nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
            nameLbl.Font = Enum.Font.GothamBold
            nameLbl.ZIndex = 123
            nameLbl.Parent = row

            local userLbl = Instance.new("TextLabel")
            userLbl.Size = UDim2.new(1, rightOffset, 0, 15)
            userLbl.Position = UDim2.new(0, 46, 0, 24)
            userLbl.BackgroundTransparency = 1
            userLbl.Text = "@" .. plr.Name
            userLbl.TextColor3 = THEME.TextMuted
            userLbl.TextSize = 10
            userLbl.TextXAlignment = Enum.TextXAlignment.Left
            userLbl.TextTruncate = Enum.TextTruncate.AtEnd
            userLbl.Font = Enum.Font.Gotham
            userLbl.ZIndex = 123
            userLbl.Parent = row

            if not isRemoveMode then
                local joinTime = playerJoinTimes[plr.UserId] or now
                local timeLbl = Instance.new("TextLabel")
                timeLbl.Size = UDim2.new(0, 48, 0, 20)
                timeLbl.Position = UDim2.new(1, -86, 0.5, -10)
                timeLbl.BackgroundTransparency = 1
                timeLbl.Text = formatElapsed(now - joinTime)
                timeLbl.TextColor3 = THEME.RedBright
                timeLbl.TextSize = 11
                timeLbl.TextXAlignment = Enum.TextXAlignment.Right
                timeLbl.Font = Enum.Font.GothamBold
                timeLbl.ZIndex = 123
                timeLbl.Parent = row
            end

            local tickBtn = Instance.new("TextButton")
            tickBtn.Size = UDim2.new(0, 28, 0, 28)
            tickBtn.Position = UDim2.new(1, -34, 0.5, -14)
            tickBtn.BackgroundColor3 = activeTick and THEME.RedPrimary or THEME.BgCard
            tickBtn.Text = activeTick and "✓" or ""
            tickBtn.TextColor3 = THEME.TextWhite
            tickBtn.TextSize = 16
            tickBtn.Font = Enum.Font.GothamBlack
            tickBtn.ZIndex = 124
            tickBtn.Parent = row
            addCorner(tickBtn, 7)
            addStroke(tickBtn, activeTick and THEME.RedBright or THEME.StrokeSoft, 1.4, 0)

            tickBtn.MouseButton1Click:Connect(function()
                if isRemoveMode then
                    local nextState = not (hiddenPlayerSet[plr.UserId] == true)
                    hiddenPlayerSet[plr.UserId] = nextState
                    setCharacterLocallyHidden(plr, nextState)
                else
                    local newState = not (selectedTargetSet[plr.UserId] == true)
                    selectedTargetSet[plr.UserId] = newState
                end
                refreshNotifyList()
            end)
        end
    end
end

removeModeBtn.MouseButton1Click:Connect(function()
    notifyPanelMode = (notifyPanelMode == "REMOVE") and "NOTIFY" or "REMOVE"
    applyPanelModeUI()
    refreshNotifyList()
end)

songModeBtn.MouseButton1Click:Connect(function()
    notifyPanelMode = (notifyPanelMode == "SONG") and "NOTIFY" or "SONG"
    applyPanelModeUI()
end)

searchBox:GetPropertyChangedSignal("Text"):Connect(function()
    if notifyPanelMode == "REMOVE" then
        refreshNotifyList()
    end
end)

autoAllTickBtn.MouseButton1Click:Connect(function()
    autoAllTickEnabled = not autoAllTickEnabled
    if autoAllTickEnabled then
        autoAllTickBtn.Text = "AUTO ALL TICK: ON"
        autoAllTickBtn.BackgroundColor3 = THEME.RedPrimary
        autoAllTickBtn.TextColor3 = THEME.TextWhite
        for _, plr in ipairs(Players:GetPlayers()) do
            selectedTargetSet[plr.UserId] = true
        end
    else
        autoAllTickBtn.Text = "AUTO ALL TICK: OFF"
        autoAllTickBtn.BackgroundColor3 = THEME.BgInput
        autoAllTickBtn.TextColor3 = THEME.TextMuted
        table.clear(selectedTargetSet)
    end
    refreshNotifyList()
end)

tagsPanelBtn.MouseButton1Click:Connect(function()
    tagsEnabled = not tagsEnabled
    if tagsEnabled then
        tagsPanelBtn.Text = "TAGS: ON"
        tagsPanelBtn.BackgroundColor3 = THEME.RedPrimary
        tagsPanelBtn.TextColor3 = THEME.TextWhite
    else
        tagsPanelBtn.Text = "TAGS: OFF"
        tagsPanelBtn.BackgroundColor3 = THEME.BgInput
        tagsPanelBtn.TextColor3 = THEME.TextMuted
    end
    refreshAllLiveUserTags()
end)

targetToggleBtn.MouseButton1Click:Connect(function()
    targetNotifyEnabled = not targetNotifyEnabled
    if targetNotifyEnabled then
        targetToggleBtn.Text = "TARGET: ON"
        targetToggleBtn.BackgroundColor3 = THEME.RedPrimary
        targetToggleBtn.TextColor3 = THEME.TextWhite
    else
        targetToggleBtn.Text = "TARGET: OFF"
        targetToggleBtn.BackgroundColor3 = THEME.BgInput
        targetToggleBtn.TextColor3 = THEME.TextMuted
    end
end)

friendToggleBtn.MouseButton1Click:Connect(function()
    friendNotifyEnabled = not friendNotifyEnabled
    if friendNotifyEnabled then
        friendToggleBtn.Text = "FRIEND: ON"
        friendToggleBtn.BackgroundColor3 = THEME.RedPrimary
        friendToggleBtn.TextColor3 = THEME.TextWhite
    else
        friendToggleBtn.Text = "FRIEND: OFF"
        friendToggleBtn.BackgroundColor3 = THEME.BgInput
        friendToggleBtn.TextColor3 = THEME.TextMuted
    end
end)

notifyBtn.MouseButton1Click:Connect(function()
    notifyPanel.Visible = not notifyPanel.Visible
    if notifyPanel.Visible then
        applyPanelModeUI()
        refreshNotifyList()
    end
end)

task.spawn(function()
    while persistentGui and persistentGui.Parent do
        task.wait(1)
        if notifyPanel.Visible and notifyPanelMode == "NOTIFY" then
            refreshNotifyList()
        end
    end
end)

-- Skip Intro Button
local skipBtn = Instance.new("TextButton")
skipBtn.Name = "SkipIntroButton"
skipBtn.Size = UDim2.new(0, 174, 0, 40)
skipBtn.AnchorPoint = Vector2.new(0.5, 0)
skipBtn.Position = UDim2.new(0.5, 0, 0, 14)
skipBtn.BackgroundColor3 = THEME.RedDeep
skipBtn.BackgroundTransparency = 0
skipBtn.Text = "SKIP INTRO  →"
skipBtn.TextColor3 = THEME.TextWhite
skipBtn.TextSize = 13
skipBtn.Font = Enum.Font.GothamBlack
skipBtn.Active = true
skipBtn.ZIndex = 999
skipBtn.Parent = skipGui
addCorner(skipBtn, 10)
addStroke(skipBtn, THEME.RedBright, 1.8, 0)
addHoverEffect(skipBtn, THEME.RedDeep, THEME.RedPrimary)

local showFullLoadingScreen, showGenderScreen, showNameScreen, showGangScreen, showTargetScreen, showTargetInputScreen, executeAndLoad, loadMainHubScript

function loadMainHubScript()
    if hasLoadedMainHub then return end
    hasLoadedMainHub = true
    stopIntroSong()
    markLocalPlayerAsLiveUser()
    pcall(function()
        local ok, content = pcall(function()
            return universalHttpGet(MAIN_SCRIPT_URL)
        end)
        if ok and content then
            loadstring(content)()
        end
    end)
end

skipBtn.MouseButton1Click:Connect(function()
    if isSkippingIntro then return end
    isSkippingIntro = true
    stopIntroSong()
    skipBtn.Visible = false
    if skipGui then skipGui:Destroy() end
    if introGui then introGui:Destroy() end
    loadMainHubScript()
end)

local function clearCurrentUI()
    if not introGui or not introGui.Parent then return end
    for _, child in ipairs(introGui:GetChildren()) do
        child:Destroy()
    end
end

local function createPremiumBackdrop()
    local bg = Instance.new("Frame")
    bg.Name = "Backdrop"
    bg.Size = UDim2.new(1, 0, 1, 0)
    bg.BackgroundColor3 = THEME.BgDark
    bg.BorderSizePixel = 0
    bg.ZIndex = 0
    bg.Parent = introGui

    local grad = Instance.new("UIGradient")
    grad.Rotation = 135
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 6, 11)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(9, 4, 7)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 7, 14)),
    })
    grad.Parent = bg

    -- Soft radial crimson glow layers in background
    local auraTop = Instance.new("Frame")
    auraTop.Size = UDim2.new(0.75, 0, 0.55, 0)
    auraTop.AnchorPoint = Vector2.new(0.5, 0.5)
    auraTop.Position = UDim2.new(0.5, 0, 0.16, 0)
    auraTop.BackgroundColor3 = THEME.RedPrimary
    auraTop.BackgroundTransparency = 0.86
    auraTop.BorderSizePixel = 0
    auraTop.ZIndex = 1
    auraTop.Parent = bg
    addCorner(auraTop, 999)

    local auraBottom = Instance.new("Frame")
    auraBottom.Size = UDim2.new(0.85, 0, 0.45, 0)
    auraBottom.AnchorPoint = Vector2.new(0.5, 0.5)
    auraBottom.Position = UDim2.new(0.5, 0, 0.92, 0)
    auraBottom.BackgroundColor3 = THEME.RedDeep
    auraBottom.BackgroundTransparency = 0.82
    auraBottom.BorderSizePixel = 0
    auraBottom.ZIndex = 1
    auraBottom.Parent = bg
    addCorner(auraBottom, 999)

    -- Subtle horizontal crimson scanlines
    for s = 1, 10 do
        local line = Instance.new("Frame")
        line.Size = UDim2.new(1, 0, 0, 1)
        line.Position = UDim2.new(0, 0, s / 11, 0)
        line.BackgroundColor3 = THEME.RedBright
        line.BackgroundTransparency = 0.93
        line.BorderSizePixel = 0
        line.ZIndex = 1
        line.Parent = bg
    end

    -- Floating crimson embers
    for i = 1, 18 do
        local dot = Instance.new("Frame")
        local size = math.random(2, 5)
        dot.Size = UDim2.new(0, size, 0, size)
        dot.Position = UDim2.new(math.random() * 0.96 + 0.02, 0, math.random() * 0.96 + 0.02, 0)
        dot.BackgroundColor3 = (i % 2 == 0) and THEME.RedBright or THEME.RedPrimary
        dot.BackgroundTransparency = math.random(45, 78) / 100
        dot.BorderSizePixel = 0
        dot.ZIndex = 1
        dot.Parent = bg
        addCorner(dot, 99)

        task.spawn(function()
            while dot and dot.Parent and not isSkippingIntro do
                local targetY = math.random(5, 95) / 100
                local targetX = math.clamp(dot.Position.X.Scale + (math.random(-10, 10) / 100), 0.02, 0.98)
                local dur = math.random(30, 60) / 10
                TweenService:Create(dot, TweenInfo.new(dur, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                    Position = UDim2.new(targetX, 0, targetY, 0),
                    BackgroundTransparency = math.random(35, 84) / 100
                }):Play()
                task.wait(dur)
            end
        end)
    end

    -- Falling letters rain from top (AYANUU HUB)
    local rainChars = {"A", "Y", "A", "N", "U", "U", "H", "U", "B"}
    for r = 1, 26 do
        local glyph = Instance.new("TextLabel")
        local ch = rainChars[(r % #rainChars) + 1]
        local xScale = ((r - 0.5) / 26) + (math.random(-15, 15) / 1000)
        local startY = -math.random(5, 100) / 100
        local fSize = math.random(14, 24)
        glyph.Size = UDim2.new(0, 28, 0, 32)
        glyph.Position = UDim2.new(math.clamp(xScale, 0.02, 0.96), 0, startY, 0)
        glyph.BackgroundTransparency = 1
        glyph.Text = ch
        glyph.TextColor3 = (r % 3 == 0) and THEME.RedBright or THEME.RedPrimary
        glyph.TextTransparency = math.random(55, 82) / 100
        glyph.TextSize = fSize
        glyph.Font = Enum.Font.GothamBlack
        glyph.ZIndex = 2
        glyph.Parent = bg

        task.spawn(function()
            task.wait(math.random(0, 25) / 10)
            while glyph and glyph.Parent and not isSkippingIntro do
                local fallDur = math.random(32, 62) / 10
                local driftX = math.clamp(glyph.Position.X.Scale + (math.random(-3, 3) / 100), 0.02, 0.96)
                glyph.Position = UDim2.new(driftX, 0, -0.08, 0)
                glyph.TextTransparency = math.random(50, 78) / 100
                local tw = TweenService:Create(glyph, TweenInfo.new(fallDur, Enum.EasingStyle.Linear), {
                    Position = UDim2.new(driftX, 0, 1.08, 0),
                    TextTransparency = 0.92
                })
                tw:Play()
                tw.Completed:Wait()
            end
        end)
    end

    return bg
end

local function createCard(parent, width, height, titleText, subtitleText)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(0, width, 0, height)
    card.Position = UDim2.new(0.5, -width / 2, 0.5, -height / 2)
    card.BackgroundColor3 = THEME.BgCard
    card.BackgroundTransparency = 0.05
    card.BorderSizePixel = 0
    card.ZIndex = 5
    card.Parent = parent
    addCorner(card, 18)

    local stroke = addStroke(card, THEME.RedPrimary, 1.8, 0.08)
    local strokeGrad = Instance.new("UIGradient")
    strokeGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, THEME.RedBright),
        ColorSequenceKeypoint.new(0.5, THEME.RedDeep),
        ColorSequenceKeypoint.new(1, THEME.RedBright),
    })
    strokeGrad.Parent = stroke

    local topAccent = Instance.new("Frame")
    topAccent.Size = UDim2.new(0, 76, 0, 4)
    topAccent.Position = UDim2.new(0.5, -38, 0, 14)
    topAccent.BackgroundColor3 = THEME.RedPrimary
    topAccent.BorderSizePixel = 0
    topAccent.ZIndex = 6
    topAccent.Parent = card
    addCorner(topAccent, 99)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -32, 0, 32)
    title.Position = UDim2.new(0, 16, 0, 28)
    title.BackgroundTransparency = 1
    title.Text = titleText
    title.TextColor3 = THEME.TextWhite
    title.TextSize = 21
    title.Font = Enum.Font.GothamBlack
    title.ZIndex = 6
    title.Parent = card

    local subtitle = Instance.new("TextLabel")
    subtitle.Size = UDim2.new(1, -32, 0, 20)
    subtitle.Position = UDim2.new(0, 16, 0, 62)
    subtitle.BackgroundTransparency = 1
    subtitle.Text = subtitleText
    subtitle.TextColor3 = THEME.TextMuted
    subtitle.TextSize = 13
    subtitle.Font = Enum.Font.Gotham
    subtitle.ZIndex = 6
    subtitle.Parent = card

    card.Size = UDim2.new(0, width * 0.94, 0, height * 0.94)
    card.Position = UDim2.new(0.5, -(width * 0.94) / 2, 0.5, -(height * 0.94) / 2)
    TweenService:Create(card, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, width, 0, height),
        Position = UDim2.new(0.5, -width / 2, 0.5, -height / 2)
    }):Play()

    return card
end

function showFullLoadingScreen()
    if isSkippingIntro then return end
    clearCurrentUI()

    local bg = createPremiumBackdrop()

    local center = Instance.new("Frame")
    center.Size = UDim2.new(0, 460, 0, 290)
    center.Position = UDim2.new(0.5, -230, 0.5, -145)
    center.BackgroundColor3 = THEME.BgCard
    center.BackgroundTransparency = 0.12
    center.BorderSizePixel = 0
    center.ZIndex = 5
    center.Parent = bg
    addCorner(center, 24)

    local cardStroke = addStroke(center, THEME.RedPrimary, 2, 0.12)
    local strokeGrad = Instance.new("UIGradient")
    strokeGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, THEME.RedBright),
        ColorSequenceKeypoint.new(0.5, THEME.RedDeep),
        ColorSequenceKeypoint.new(1, THEME.RedBright),
    })
    strokeGrad.Parent = cardStroke

    task.spawn(function()
        while strokeGrad and strokeGrad.Parent and not isSkippingIntro do
            strokeGrad.Rotation = (strokeGrad.Rotation + 2) % 360
            task.wait(0.03)
        end
    end)

    local outerRing = Instance.new("Frame")
    outerRing.Size = UDim2.new(0, 78, 0, 78)
    outerRing.Position = UDim2.new(0.5, -39, 0, 22)
    outerRing.BackgroundTransparency = 1
    outerRing.BorderSizePixel = 0
    outerRing.ZIndex = 6
    outerRing.Parent = center
    addCorner(outerRing, 99)
    local outerStroke = addStroke(outerRing, THEME.RedPrimary, 1.8, 0.35)

    local emblemRing = Instance.new("Frame")
    emblemRing.Size = UDim2.new(0, 64, 0, 64)
    emblemRing.Position = UDim2.new(0.5, -32, 0, 29)
    emblemRing.BackgroundColor3 = Color3.fromRGB(38, 10, 16)
    emblemRing.BorderSizePixel = 0
    emblemRing.ZIndex = 7
    emblemRing.Parent = center
    addCorner(emblemRing, 99)
    local ringStroke = addStroke(emblemRing, THEME.RedBright, 2.5, 0)

    local emblemText = Instance.new("TextLabel")
    emblemText.Size = UDim2.new(1, 0, 1, 0)
    emblemText.BackgroundTransparency = 1
    emblemText.Text = "A"
    emblemText.TextColor3 = THEME.RedBright
    emblemText.TextSize = 30
    emblemText.Font = Enum.Font.GothamBlack
    emblemText.ZIndex = 8
    emblemText.Parent = emblemRing

    task.spawn(function()
        while emblemRing and emblemRing.Parent and not isSkippingIntro do
            TweenService:Create(outerStroke, TweenInfo.new(0.95, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                Thickness = 3.5, Transparency = 0.65
            }):Play()
            TweenService:Create(ringStroke, TweenInfo.new(0.95, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                Thickness = 3.5, Transparency = 0.25
            }):Play()
            task.wait(0.95)
            TweenService:Create(outerStroke, TweenInfo.new(0.95, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                Thickness = 1.5, Transparency = 0.25
            }):Play()
            TweenService:Create(ringStroke, TweenInfo.new(0.95, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                Thickness = 2, Transparency = 0
            }):Play()
            task.wait(0.95)
        end
    end)

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -20, 0, 36)
    titleLabel.Position = UDim2.new(0, 10, 0, 112)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = "AYANUU HUB"
    titleLabel.TextColor3 = THEME.TextWhite
    titleLabel.TextSize = 31
    titleLabel.Font = Enum.Font.GothamBlack
    titleLabel.ZIndex = 6
    titleLabel.Parent = center

    local subLabel = Instance.new("TextLabel")
    subLabel.Size = UDim2.new(1, -20, 0, 18)
    subLabel.Position = UDim2.new(0, 10, 0, 148)
    subLabel.BackgroundTransparency = 1
    subLabel.Text = "PREMIUM CRIMSON EDITION  •  MADE BY AYANUU"
    subLabel.TextColor3 = THEME.RedBright
    subLabel.TextSize = 11
    subLabel.Font = Enum.Font.GothamBold
    subLabel.ZIndex = 6
    subLabel.Parent = center

    local barBg = Instance.new("Frame")
    barBg.Size = UDim2.new(0, 376, 0, 12)
    barBg.Position = UDim2.new(0.5, -188, 0, 190)
    barBg.BackgroundColor3 = Color3.fromRGB(32, 13, 18)
    barBg.BorderSizePixel = 0
    barBg.ClipsDescendants = true
    barBg.ZIndex = 6
    barBg.Parent = center
    addCorner(barBg, 99)
    addStroke(barBg, THEME.StrokeSoft, 1.2, 0.2)

    local barFill = Instance.new("Frame")
    barFill.Size = UDim2.new(0, 0, 1, 0)
    barFill.BackgroundColor3 = THEME.RedPrimary
    barFill.BorderSizePixel = 0
    barFill.ClipsDescendants = true
    barFill.ZIndex = 7
    barFill.Parent = barBg
    addCorner(barFill, 99)

    local barGrad = Instance.new("UIGradient")
    barGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, THEME.RedDeep),
        ColorSequenceKeypoint.new(0.55, THEME.RedPrimary),
        ColorSequenceKeypoint.new(1, THEME.RedBright),
    })
    barGrad.Parent = barFill

    local shimmer = Instance.new("Frame")
    shimmer.Size = UDim2.new(0, 60, 1, 0)
    shimmer.Position = UDim2.new(-0.3, 0, 0, 0)
    shimmer.BackgroundColor3 = Color3.fromRGB(255, 220, 225)
    shimmer.BackgroundTransparency = 0.6
    shimmer.BorderSizePixel = 0
    shimmer.ZIndex = 8
    shimmer.Parent = barFill
    task.spawn(function()
        while shimmer and shimmer.Parent and not isSkippingIntro do
            shimmer.Position = UDim2.new(-0.3, 0, 0, 0)
            TweenService:Create(shimmer, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                Position = UDim2.new(1.2, 0, 0, 0)
            }):Play()
            task.wait(1.3)
        end
    end)

    local statusLabel = Instance.new("TextLabel")
    statusLabel.Size = UDim2.new(0, 280, 0, 24)
    statusLabel.Position = UDim2.new(0, 42, 0, 212)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Text = "Initializing core modules..."
    statusLabel.TextColor3 = THEME.TextMuted
    statusLabel.TextSize = 13
    statusLabel.TextXAlignment = Enum.TextXAlignment.Left
    statusLabel.Font = Enum.Font.Gotham
    statusLabel.ZIndex = 6
    statusLabel.Parent = center

    local percentLabel = Instance.new("TextLabel")
    percentLabel.Size = UDim2.new(0, 70, 0, 24)
    percentLabel.Position = UDim2.new(1, -112, 0, 212)
    percentLabel.BackgroundTransparency = 1
    percentLabel.Text = "0%"
    percentLabel.TextColor3 = THEME.RedBright
    percentLabel.TextSize = 13
    percentLabel.TextXAlignment = Enum.TextXAlignment.Right
    percentLabel.Font = Enum.Font.GothamBold
    percentLabel.ZIndex = 6
    percentLabel.Parent = center

    local steps = {
        { pct = 0.25, text = "Initializing files...", waitTime = 0.5 },
        { pct = 0.55, text = "Bypassing security...", waitTime = 0.6 },
        { pct = 0.85, text = "Loading crimson interface...", waitTime = 0.6 },
        { pct = 1.00, text = "READY", waitTime = 0.4 },
    }

    task.spawn(function()
        local currentPct = 0
        for _, step in ipairs(steps) do
            if isSkippingIntro then return end
            statusLabel.Text = step.text
            TweenService:Create(barFill, TweenInfo.new(step.waitTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Size = UDim2.new(step.pct, 0, 1, 0)
            }):Play()

            local targetInt = math.floor(step.pct * 100)
            local tickCount = 10
            for t = 1, tickCount do
                if isSkippingIntro then return end
                local val = math.floor(currentPct + (targetInt - currentPct) * (t / tickCount))
                percentLabel.Text = tostring(val) .. "%"
                task.wait(step.waitTime / tickCount)
            end
            currentPct = targetInt
        end
        task.wait(0.25)
        if not isSkippingIntro then
            showGenderScreen()
        end
    end)
end

function showGenderScreen()
    if isSkippingIntro then return end
    clearCurrentUI()

    local bg = createPremiumBackdrop()
    local card = createCard(bg, 400, 250, "SELECT BOY OR GIRL", "Your intro message depends on this")

    local boyBtn = Instance.new("TextButton")
    boyBtn.Size = UDim2.new(0, 168, 0, 86)
    boyBtn.Position = UDim2.new(0, 24, 0, 114)
    boyBtn.BackgroundColor3 = THEME.BgInput
    boyBtn.Text = "♂  BOY"
    boyBtn.TextColor3 = THEME.TextWhite
    boyBtn.TextSize = 18
    boyBtn.Font = Enum.Font.GothamBold
    boyBtn.ZIndex = 6
    boyBtn.Parent = card
    addCorner(boyBtn, 14)
    addStroke(boyBtn, THEME.RedPrimary, 1.6, 0.2)
    addHoverEffect(boyBtn, THEME.BgInput, THEME.RedDeep)

    boyBtn.MouseButton1Click:Connect(function()
        selectedGender = "Boy"
        showNameScreen()
    end)

    local girlBtn = Instance.new("TextButton")
    girlBtn.Size = UDim2.new(0, 168, 0, 86)
    girlBtn.Position = UDim2.new(1, -192, 0, 114)
    girlBtn.BackgroundColor3 = THEME.BgInput
    girlBtn.Text = "♀  GIRL"
    girlBtn.TextColor3 = THEME.TextWhite
    girlBtn.TextSize = 18
    girlBtn.Font = Enum.Font.GothamBold
    girlBtn.ZIndex = 6
    girlBtn.Parent = card
    addCorner(girlBtn, 14)
    addStroke(girlBtn, THEME.RedBright, 1.6, 0.2)
    addHoverEffect(girlBtn, THEME.BgInput, Color3.fromRGB(165, 22, 52))

    girlBtn.MouseButton1Click:Connect(function()
        selectedGender = "Girl"
        showNameScreen()
    end)
end

function showNameScreen()
    if isSkippingIntro then return end
    clearCurrentUI()

    local bg = createPremiumBackdrop()
    local card = createCard(bg, 400, 250, "ENTER YOUR NAME", "Your name will be used in the script")

    local textBox = Instance.new("TextBox")
    textBox.Size = UDim2.new(1, -48, 0, 46)
    textBox.Position = UDim2.new(0, 24, 0, 108)
    textBox.BackgroundColor3 = THEME.BgInput
    textBox.PlaceholderText = "Enter your name..."
    textBox.PlaceholderColor3 = THEME.TextMuted
    textBox.Text = ""
    textBox.TextColor3 = THEME.TextWhite
    textBox.TextSize = 15
    textBox.Font = Enum.Font.Gotham
    textBox.ZIndex = 6
    textBox.Parent = card
    addCorner(textBox, 12)
    addStroke(textBox, THEME.StrokeSoft, 1.4, 0)

    local enterBtn = Instance.new("TextButton")
    enterBtn.Size = UDim2.new(1, -48, 0, 46)
    enterBtn.Position = UDim2.new(0, 24, 0, 168)
    enterBtn.BackgroundColor3 = THEME.RedPrimary
    enterBtn.Text = "ENTER  →"
    enterBtn.TextColor3 = THEME.TextWhite
    enterBtn.TextSize = 15
    enterBtn.Font = Enum.Font.GothamBold
    enterBtn.ZIndex = 6
    enterBtn.Parent = card
    addCorner(enterBtn, 12)
    addHoverEffect(enterBtn, THEME.RedPrimary, THEME.RedBright)

    enterBtn.MouseButton1Click:Connect(function()
        if textBox.Text ~= "" then
            enteredName = textBox.Text
            showGangScreen()
        end
    end)
end

function showGangScreen()
    if isSkippingIntro then return end
    clearCurrentUI()

    local bg = createPremiumBackdrop()
    local card = createCard(bg, 430, 250, "ENTER YOUR GANG NAMES", "Enter Gang 1 and Gang 2 names side by side")

    local gangBox1 = Instance.new("TextBox")
    gangBox1.Size = UDim2.new(0, 184, 0, 46)
    gangBox1.Position = UDim2.new(0, 24, 0, 108)
    gangBox1.BackgroundColor3 = THEME.BgInput
    gangBox1.PlaceholderText = "Gang 1 name..."
    gangBox1.PlaceholderColor3 = THEME.TextMuted
    gangBox1.Text = ""
    gangBox1.TextColor3 = THEME.TextWhite
    gangBox1.TextSize = 15
    gangBox1.Font = Enum.Font.Gotham
    gangBox1.ZIndex = 6
    gangBox1.Parent = card
    addCorner(gangBox1, 12)
    addStroke(gangBox1, THEME.StrokeSoft, 1.4, 0)

    local gangBox2 = Instance.new("TextBox")
    gangBox2.Size = UDim2.new(0, 184, 0, 46)
    gangBox2.Position = UDim2.new(1, -208, 0, 108)
    gangBox2.BackgroundColor3 = THEME.BgInput
    gangBox2.PlaceholderText = "Gang 2 name..."
    gangBox2.PlaceholderColor3 = THEME.TextMuted
    gangBox2.Text = ""
    gangBox2.TextColor3 = THEME.TextWhite
    gangBox2.TextSize = 15
    gangBox2.Font = Enum.Font.Gotham
    gangBox2.ZIndex = 6
    gangBox2.Parent = card
    addCorner(gangBox2, 12)
    addStroke(gangBox2, THEME.StrokeSoft, 1.4, 0)

    local enterBtn = Instance.new("TextButton")
    enterBtn.Size = UDim2.new(1, -48, 0, 46)
    enterBtn.Position = UDim2.new(0, 24, 0, 168)
    enterBtn.BackgroundColor3 = THEME.RedPrimary
    enterBtn.Text = "ENTER  →"
    enterBtn.TextColor3 = THEME.TextWhite
    enterBtn.TextSize = 15
    enterBtn.Font = Enum.Font.GothamBold
    enterBtn.ZIndex = 6
    enterBtn.Parent = card
    addCorner(enterBtn, 12)
    addHoverEffect(enterBtn, THEME.RedPrimary, THEME.RedBright)

    enterBtn.MouseButton1Click:Connect(function()
        if gangBox1.Text ~= "" then
            enteredGang1 = gangBox1.Text
            enteredGang2 = gangBox2.Text
            showTargetScreen()
        end
    end)
end

function showTargetScreen()
    if isSkippingIntro then return end
    clearCurrentUI()

    local bg = createPremiumBackdrop()
    local card = createCard(bg, 400, 250, "DO YOU HAVE A TARGET?", "YES opens target box, NO skips it")

    local yesBtn = Instance.new("TextButton")
    yesBtn.Size = UDim2.new(0, 168, 0, 82)
    yesBtn.Position = UDim2.new(0, 24, 0, 116)
    yesBtn.BackgroundColor3 = THEME.RedPrimary
    yesBtn.Text = "YES"
    yesBtn.TextColor3 = THEME.TextWhite
    yesBtn.TextSize = 18
    yesBtn.Font = Enum.Font.GothamBold
    yesBtn.ZIndex = 6
    yesBtn.Parent = card
    addCorner(yesBtn, 14)
    addHoverEffect(yesBtn, THEME.RedPrimary, THEME.RedBright)

    yesBtn.MouseButton1Click:Connect(function()
        showTargetInputScreen()
    end)

    local noBtn = Instance.new("TextButton")
    noBtn.Size = UDim2.new(0, 168, 0, 82)
    noBtn.Position = UDim2.new(1, -192, 0, 116)
    noBtn.BackgroundColor3 = THEME.BgInput
    noBtn.Text = "NO"
    noBtn.TextColor3 = THEME.TextWhite
    noBtn.TextSize = 18
    noBtn.Font = Enum.Font.GothamBold
    noBtn.ZIndex = 6
    noBtn.Parent = card
    addCorner(noBtn, 14)
    addStroke(noBtn, THEME.StrokeSoft, 1.5, 0)
    addHoverEffect(noBtn, THEME.BgInput, Color3.fromRGB(50, 20, 26))

    noBtn.MouseButton1Click:Connect(function()
        targetName = "NONE"
        executeAndLoad()
    end)
end

function showTargetInputScreen()
    if isSkippingIntro then return end
    clearCurrentUI()

    local bg = createPremiumBackdrop()
    local card = createCard(bg, 400, 250, "ENTER TARGET NAME", "Type target name (e.g. TALHA)")

    local textBox = Instance.new("TextBox")
    textBox.Size = UDim2.new(1, -48, 0, 46)
    textBox.Position = UDim2.new(0, 24, 0, 108)
    textBox.BackgroundColor3 = THEME.BgInput
    textBox.PlaceholderText = "Enter target name..."
    textBox.PlaceholderColor3 = THEME.TextMuted
    textBox.Text = ""
    textBox.TextColor3 = THEME.TextWhite
    textBox.TextSize = 15
    textBox.Font = Enum.Font.Gotham
    textBox.ZIndex = 6
    textBox.Parent = card
    addCorner(textBox, 12)
    addStroke(textBox, THEME.StrokeSoft, 1.4, 0)

    local enterBtn = Instance.new("TextButton")
    enterBtn.Size = UDim2.new(1, -48, 0, 46)
    enterBtn.Position = UDim2.new(0, 24, 0, 168)
    enterBtn.BackgroundColor3 = THEME.RedPrimary
    enterBtn.Text = "CONFIRM TARGET  →"
    enterBtn.TextColor3 = THEME.TextWhite
    enterBtn.TextSize = 15
    enterBtn.Font = Enum.Font.GothamBold
    enterBtn.ZIndex = 6
    enterBtn.Parent = card
    addCorner(enterBtn, 12)
    addHoverEffect(enterBtn, THEME.RedPrimary, THEME.RedBright)

    enterBtn.MouseButton1Click:Connect(function()
        if textBox.Text ~= "" then
            targetName = textBox.Text
            syncTargetNameToSet()
            if refreshNotifyList then pcall(refreshNotifyList) end
            executeAndLoad()
        end
    end)
end

function executeAndLoad()
    if isSkippingIntro then return end
    stopIntroSong()
    skipBtn.Visible = false
    if introGui then introGui:Destroy() end

    markLocalPlayerAsLiveUser()
    syncTargetNameToSet()

    local userUpper = string.upper(enteredName)
    local targetUpper = string.upper(targetName)

    task.spawn(function()
        task.wait(0.3)
        if isSkippingIntro then return end

        local gangDisplay = string.upper(enteredGang1)
        if enteredGang2 ~= "" then
            gangDisplay = string.upper(enteredGang1) .. " X " .. string.upper(enteredGang2)
        end

        if selectedGender == "Girl" then
            sendChatMessage("🎀@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@" .. userUpper .. "HUB LOADED...🎀")
            task.wait(0.8)
            if isSkippingIntro then return end
            sendChatMessage("🌺SCRIPT BY " .. userUpper .. " THE QUEEN OF THE SERVER🌺")
            task.wait(0.8)
            if isSkippingIntro then return end
            sendChatMessage(gangDisplay .. " ON TOP 👌😍 BEST GANG EVER " .. gangDisplay .. " ⛩️🥷")
            task.wait(0.8)
            if isSkippingIntro then return end
            if targetName ~= "NONE" then
                sendChatMessage("👺" .. userUpper .. " HUB LOAD KARLIA " .. targetUpper .. " AP TUMARI PITI PITI HOGI 👺⛩️ ENJOY THE SHOW ⛩️")
            end
        else
            sendChatMessage("SCRIPT BY " .. userUpper .. " THE KING OF THE SERVER")
            task.wait(0.8)
            if isSkippingIntro then return end
            sendChatMessage("💥@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@" .. userUpper .. "HUB LOADED...💥")
            task.wait(0.8)
            if isSkippingIntro then return end
            sendChatMessage(gangDisplay .. " ON TOP 👌😍 BEST GANG EVER " .. gangDisplay .. " ⛩️🥷")
            task.wait(0.8)
            if isSkippingIntro then return end
            if targetName ~= "NONE" then
                sendChatMessage("👽 " .. targetUpper .. " YOUR PAPA 😍 " .. userUpper .. " NE APNA " .. userUpper .. " HUB LOAD KRLIYA 👽⛩️, ENJOY THE SHOW 👌")
            end
        end

        task.wait(0.5)
        loadMainHubScript()
    end)
end

-- Launch!
playIntroSong()
showFullLoadingScreen()
