local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
	repeat
		task.wait()
		LocalPlayer = Players.LocalPlayer
	until LocalPlayer
end

local function resolveGuiParent()
	local okCore, core = pcall(function()
		return game:GetService("CoreGui")
	end)
	if okCore and core then
		local okTest = pcall(function()
			local probe = Instance.new("Frame")
			probe.Parent = core
			probe:Destroy()
		end)
		if okTest then
			return core
		end
	end
	return LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui")
end

local guiParent = resolveGuiParent()

pcall(function()
	local old = guiParent:FindFirstChild("RivalsBasicHubUI")
	if old then
		old:Destroy()
	end
end)

local function detectInitialDevice()
	local okVr, vr = pcall(function()
		return UserInputService.VREnabled
	end)
	if okVr and vr then
		return "VR"
	end
	local okTenFoot, tenFoot = pcall(function()
		return GuiService:IsTenFootInterface()
	end)
	if okTenFoot and tenFoot then
		return "Controller"
	end
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		return "Mobile"
	end
	return "Computer"
end

local State = {
	Device = detectInitialDevice(),
	Aimbot = false,
	AimSpeed = 0.35,
	SilentAim = false,
	SilentHitChance = 0.95,
	Ragebot = false,
	RageHeight = 10,
	RageAimSpeed = 0.75,
	Noclip = false,
	Fly = false,
	FlySpeed = 55,
	ShowFOV = false,
	FOVRadius = 170,
	FOVOffsetY = 0.42,
	ESP = false
}

local DEVICE_TEXT_MAP = {
	Mobile = "Mobile",
	Computer = "Computer",
	Mouse = "Mouse",
	Controller = "Controller",
	VR = "VR",
	None = ""
}

local DEVICE_ICONS = {
	Mobile = {"📱", "📲", "▯", "▮", "▪", "▫"},
	Computer = {"💻", "🖥", "⌨", "▣", "▢"},
	Mouse = {"🖱", "👆", "☝", "🖐"},
	Controller = {"🎮", "🕹", "✚", "❖"},
	VR = {"🥽", "🕶", "◉", "◎"},
	None = {""}
}

local ALL_DEVICE_ICONS = {
	"📱", "📲", "💻", "🖥", "⌨", "🖱", "👆", "☝", "🖐", "🎮", "🕹", "🥽", "🕶", "▯", "▮", "▣", "▢"
}

local function getPrimaryIcon(modeName)
	if modeName == "None" then
		return ""
	end
	local list = DEVICE_ICONS[modeName]
	return list and list[1] or "💻"
end

local function isDeviceLikeText(txt)
	if type(txt) ~= "string" or txt == "" then
		return false
	end
	for _, ic in ipairs(ALL_DEVICE_ICONS) do
		if string.find(txt, ic, 1, true) then
			return true
		end
	end
	local lower = string.lower(txt)
	if string.find(lower, "mobile", 1, true)
		or string.find(lower, "computer", 1, true)
		or string.find(lower, "mouse", 1, true)
		or string.find(lower, "controller", 1, true)
		or string.find(lower, "console", 1, true)
		or string.find(lower, "desktop", 1, true)
		or string.find(lower, "pc", 1, true)
		or string.find(lower, "vr", 1, true) then
		return true
	end
	return false
end

local function rewriteDeviceString(txt, modeName)
	local sym = getPrimaryIcon(modeName)
	local label = DEVICE_TEXT_MAP[modeName] or ""
	local out = txt
	for _, ic in ipairs(ALL_DEVICE_ICONS) do
		if string.find(out, ic, 1, true) then
			out = string.gsub(out, ic, sym)
		end
	end
	local lower = string.lower(out)
	if lower == "mobile" or lower == "computer" or lower == "mouse" or lower == "controller" or lower == "console" or lower == "desktop" or lower == "pc" or lower == "vr" then
		return label
	end
	out = string.gsub(out, "[Mm][Oo][Bb][Ii][Ll][Ee]", label)
	out = string.gsub(out, "[Cc][Oo][Mm][Pp][Uu][Tt][Ee][Rr]", label)
	out = string.gsub(out, "[Mm][Oo][Uu][Ss][Ee]", label)
	out = string.gsub(out, "[Cc][Oo][Nn][Tt][Rr][Oo][Ll][Ll][Ee][Rr]", label)
	out = string.gsub(out, "[Cc][Oo][Nn][Ss][Oo][Ll][Ee]", label)
	out = string.gsub(out, "[Dd][Ee][Ss][Kk][Tt][Oo][Pp]", label)
	out = string.gsub(out, "[Vv][Rr]", label)
	return out
end

local function rewriteImageForDevice(imgObj, modeName)
	pcall(function()
		local nameLower = string.lower(tostring(imgObj.Name or ""))
		local parentName = string.lower(tostring(imgObj.Parent and imgObj.Parent.Name or ""))
		if string.find(nameLower, "device", 1, true)
			or string.find(nameLower, "platform", 1, true)
			or string.find(nameLower, "icon", 1, true)
			or string.find(nameLower, "cursor", 1, true)
			or string.find(nameLower, "mouse", 1, true)
			or string.find(parentName, "device", 1, true)
			or string.find(parentName, "platform", 1, true) then
			if modeName == "Computer" then
				imgObj.Image = "rbxasset://textures/ui/Controls/KeyboardIcon.png"
				imgObj.ImageTransparency = 0
			elseif modeName == "Mouse" then
				imgObj.Image = "rbxasset://textures/ui/Controls/Cursor.png"
				imgObj.ImageTransparency = 0
			elseif modeName == "Mobile" then
				imgObj.Image = "rbxasset://textures/ui/Controls/TouchTapIcon.png"
				imgObj.ImageTransparency = 0
			elseif modeName == "Controller" then
				imgObj.Image = "rbxasset://textures/ui/Controls/GamepadIcon.png"
				imgObj.ImageTransparency = 0
			elseif modeName == "None" then
				imgObj.Image = ""
				imgObj.ImageTransparency = 1
			end
		end
	end)
end

local function applyDeviceToContainer(container, modeName)
	if not container then
		return
	end
	for _, obj in ipairs(container:GetDescendants()) do
		if obj:IsA("TextLabel") or obj:IsA("TextButton") then
			local txt = tostring(obj.Text or "")
			if isDeviceLikeText(txt) then
				obj.Text = rewriteDeviceString(txt, modeName)
			end
		elseif obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
			rewriteImageForDevice(obj, modeName)
		end
	end
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RivalsBasicHubUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.DisplayOrder = 999999
ScreenGui.Parent = guiParent

local function syncAllDeviceDisplays()
	pcall(function()
		local modeName = State.Device
		local char = LocalPlayer.Character
		if char then
			applyDeviceToContainer(char, modeName)
		end

		local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if playerGui then
			for _, gui in ipairs(playerGui:GetDescendants()) do
				if gui:IsA("BillboardGui") or gui:IsA("SurfaceGui") then
					local adornee = gui.Adornee
					if adornee and char and (adornee == char or adornee:IsDescendantOf(char)) then
						applyDeviceToContainer(gui, modeName)
					elseif not adornee and char then
						local pName = string.lower(tostring(gui.Parent and gui.Parent.Name or ""))
						if string.find(pName, string.lower(LocalPlayer.Name), 1, true)
							or string.find(pName, string.lower(LocalPlayer.DisplayName), 1, true) then
							applyDeviceToContainer(gui, modeName)
						end
					end
				end
			end
			for _, gui in ipairs(playerGui:GetChildren()) do
				if gui ~= ScreenGui and (gui:IsA("ScreenGui") or gui:IsA("Folder")) then
					for _, desc in ipairs(gui:GetDescendants()) do
						if desc:IsA("TextLabel") or desc:IsA("TextButton") then
							local pText = tostring(desc.Parent and desc.Parent.Name or "")
							if string.find(string.lower(pText), string.lower(LocalPlayer.Name), 1, true)
								or string.find(string.lower(pText), string.lower(LocalPlayer.DisplayName), 1, true) then
								if isDeviceLikeText(desc.Text) then
									desc.Text = rewriteDeviceString(desc.Text, modeName)
								end
							end
						end
					end
				end
			end
		end

		local coreGui = game:GetService("CoreGui")
		if coreGui and coreGui ~= ScreenGui then
			for _, gui in ipairs(coreGui:GetChildren()) do
				if gui ~= ScreenGui and gui:IsA("BillboardGui") then
					local adornee = gui.Adornee
					if adornee and char and (adornee == char or adornee:IsDescendantOf(char)) then
						applyDeviceToContainer(gui, modeName)
					end
				end
			end
		end
	end)
end

local FovFrame = Instance.new("Frame")
FovFrame.Name = "FovFrame"
FovFrame.AnchorPoint = Vector2.new(0.5, 0.5)
FovFrame.BackgroundTransparency = 1
FovFrame.BorderSizePixel = 0
FovFrame.Visible = false
FovFrame.ZIndex = 2
FovFrame.Parent = ScreenGui

pcall(function()
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = FovFrame

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 50, 50)
	stroke.Thickness = 2
	stroke.Transparency = 0
	stroke.Parent = FovFrame
end)

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 440, 0, 355)
MainFrame.Position = UDim2.new(0.5, -220, 0.14, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(22, 25, 31)
MainFrame.BorderColor3 = Color3.fromRGB(80, 92, 112)
MainFrame.BorderSizePixel = 2
MainFrame.Active = true
MainFrame.ZIndex = 10
MainFrame.Parent = ScreenGui

local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Size = UDim2.new(1, 0, 0, 26)
TitleBar.Position = UDim2.new(0, 0, 0, 0)
TitleBar.BackgroundColor3 = Color3.fromRGB(30, 35, 44)
TitleBar.BorderSizePixel = 0
TitleBar.Active = true
TitleBar.ZIndex = 12
TitleBar.Parent = MainFrame

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -76, 1, 0)
TitleLabel.Position = UDim2.new(0, 8, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "Rivals Basic Hub"
TitleLabel.TextColor3 = Color3.fromRGB(235, 240, 248)
TitleLabel.TextSize = 12
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.ZIndex = 13
TitleLabel.Parent = TitleBar

local HideButton = Instance.new("TextButton")
HideButton.Name = "HideButton"
HideButton.Size = UDim2.new(0, 62, 0, 20)
HideButton.Position = UDim2.new(1, -66, 0, 3)
HideButton.BackgroundColor3 = Color3.fromRGB(195, 50, 50)
HideButton.BorderSizePixel = 0
HideButton.Text = "Hide"
HideButton.TextColor3 = Color3.fromRGB(255, 255, 255)
HideButton.TextSize = 12
HideButton.ZIndex = 20
HideButton.Parent = TitleBar

local MiniToggleButton = Instance.new("TextButton")
MiniToggleButton.Name = "MiniToggleButton"
MiniToggleButton.Size = UDim2.new(0, 96, 0, 32)
MiniToggleButton.Position = UDim2.new(0, 14, 0.35, 0)
MiniToggleButton.BackgroundColor3 = Color3.fromRGB(30, 35, 44)
MiniToggleButton.BorderColor3 = Color3.fromRGB(85, 140, 225)
MiniToggleButton.BorderSizePixel = 2
MiniToggleButton.Text = "Open UI"
MiniToggleButton.TextColor3 = Color3.fromRGB(240, 245, 255)
MiniToggleButton.TextSize = 12
MiniToggleButton.Visible = false
MiniToggleButton.ZIndex = 30
MiniToggleButton.Parent = ScreenGui

local function setUIVisible(visible)
	MainFrame.Visible = visible
	MiniToggleButton.Visible = not visible
end

local function makeDraggable(dragHandle, targetGui, onDragState)
	local dragging = false
	local activeInput = nil
	local startPos = Vector2.new(0, 0)
	local startGuiPos = UDim2.new()

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			activeInput = input
			startPos = Vector2.new(input.Position.X, input.Position.Y)
			startGuiPos = targetGui.Position
			if onDragState then
				onDragState("began")
			end
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input == activeInput and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local dx = input.Position.X - startPos.X
			local dy = input.Position.Y - startPos.Y
			if (dx * dx + dy * dy) > 16 and onDragState then
				onDragState("moved")
			end
			targetGui.Position = UDim2.new(
				startGuiPos.X.Scale,
				startGuiPos.X.Offset + dx,
				startGuiPos.Y.Scale,
				startGuiPos.Y.Offset + dy
			)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input == activeInput then
			dragging = false
			activeInput = nil
			if onDragState then
				task.delay(0.05, function()
					onDragState("ended")
				end)
			end
		end
	end)
end

local miniMoved = false
makeDraggable(TitleBar, MainFrame, nil)
makeDraggable(MiniToggleButton, MiniToggleButton, function(phase)
	if phase == "began" then
		miniMoved = false
	elseif phase == "moved" then
		miniMoved = true
	elseif phase == "ended" then
		task.delay(0.05, function()
			miniMoved = false
		end)
	end
end)

local lastHide = 0
local function doHide()
	local now = os.clock()
	if now - lastHide < 0.08 then
		return
	end
	lastHide = now
	setUIVisible(false)
end

local lastOpen = 0
local function doOpen()
	local now = os.clock()
	if now - lastOpen < 0.08 then
		return
	end
	lastOpen = now
	if not miniMoved then
		setUIVisible(true)
	end
	miniMoved = false
end

HideButton.MouseButton1Click:Connect(doHide)
HideButton.Activated:Connect(doHide)
MiniToggleButton.MouseButton1Click:Connect(doOpen)
MiniToggleButton.Activated:Connect(doOpen)

local LeftCol = Instance.new("Frame")
LeftCol.Name = "LeftCol"
LeftCol.Size = UDim2.new(0.48, 0, 1, -32)
LeftCol.Position = UDim2.new(0, 6, 0, 29)
LeftCol.BackgroundColor3 = Color3.fromRGB(26, 30, 37)
LeftCol.BorderColor3 = Color3.fromRGB(55, 62, 75)
LeftCol.BorderSizePixel = 1
LeftCol.ZIndex = 12
LeftCol.Parent = MainFrame

local RightCol = Instance.new("Frame")
RightCol.Name = "RightCol"
RightCol.Size = UDim2.new(0.49, 0, 1, -32)
RightCol.Position = UDim2.new(0.5, 2, 0, 29)
RightCol.BackgroundColor3 = Color3.fromRGB(26, 30, 37)
RightCol.BorderColor3 = Color3.fromRGB(55, 62, 75)
RightCol.BorderSizePixel = 1
RightCol.ZIndex = 12
RightCol.Parent = MainFrame

local colCursor = {
	[LeftCol] = 4,
	[RightCol] = 4
}

local function allocY(parent, height)
	local y = colCursor[parent] or 4
	colCursor[parent] = y + height + 3
	return y
end

local function makeSection(parent, text)
	local y = allocY(parent, 13)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -12, 0, 13)
	lbl.Position = UDim2.new(0, 6, 0, y)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = Color3.fromRGB(120, 170, 245)
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 14
	lbl.Parent = parent
end

local function makeToggle(parent, text, getter, setter, onChanged)
	local y = allocY(parent, 18)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -12, 0, 18)
	btn.Position = UDim2.new(0, 6, 0, y)
	btn.BorderSizePixel = 1
	btn.TextSize = 11
	btn.ZIndex = 16
	btn.Parent = parent

	local function refresh()
		local active = getter()
		btn.BackgroundColor3 = active and Color3.fromRGB(45, 115, 215) or Color3.fromRGB(36, 41, 50)
		btn.BorderColor3 = active and Color3.fromRGB(120, 180, 255) or Color3.fromRGB(80, 90, 108)
		btn.TextColor3 = Color3.fromRGB(245, 248, 255)
		btn.Text = string.format("%s : %s", text, active and "ON" or "OFF")
	end

	local lastToggle = 0
	local function toggleAction()
		local now = os.clock()
		if now - lastToggle < 0.08 then
			return
		end
		lastToggle = now
		local nextVal = not getter()
		setter(nextVal)
		refresh()
		if onChanged then
			onChanged(nextVal)
		end
	end

	btn.MouseButton1Click:Connect(toggleAction)
	btn.Activated:Connect(toggleAction)
	refresh()
end

local deviceButtons = {}

local function refreshDeviceButtons()
	for modeName, btn in pairs(deviceButtons) do
		local selected = (State.Device == modeName)
		btn.BackgroundColor3 = selected and Color3.fromRGB(45, 115, 215) or Color3.fromRGB(36, 41, 50)
		btn.BorderColor3 = selected and Color3.fromRGB(120, 180, 255) or Color3.fromRGB(80, 90, 108)
		btn.TextColor3 = Color3.fromRGB(245, 248, 255)
	end
	syncAllDeviceDisplays()
end

local function makeDeviceButton(parent, labelText, modeName)
	local y = allocY(parent, 18)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -12, 0, 18)
	btn.Position = UDim2.new(0, 6, 0, y)
	btn.BorderSizePixel = 1
	btn.TextSize = 11
	btn.Text = labelText
	btn.ZIndex = 16
	btn.Parent = parent

	deviceButtons[modeName] = btn

	local lastClick = 0
	local function selectAction()
		local now = os.clock()
		if now - lastClick < 0.08 then
			return
		end
		lastClick = now
		State.Device = modeName
		refreshDeviceButtons()
	end

	btn.MouseButton1Click:Connect(selectAction)
	btn.Activated:Connect(selectAction)
end

local function makeSlider(parent, labelText, minVal, maxVal, step, getter, setter)
	local y = allocY(parent, 22)
	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, -12, 0, 22)
	holder.Position = UDim2.new(0, 6, 0, y)
	holder.BackgroundTransparency = 1
	holder.ZIndex = 14
	holder.Parent = parent

	local top = Instance.new("TextLabel")
	top.Size = UDim2.new(1, 0, 0, 11)
	top.Position = UDim2.new(0, 0, 0, 0)
	top.BackgroundTransparency = 1
	top.TextColor3 = Color3.fromRGB(205, 212, 222)
	top.TextSize = 10
	top.TextXAlignment = Enum.TextXAlignment.Left
	top.ZIndex = 14
	top.Parent = holder

	local bar = Instance.new("TextButton")
	bar.Size = UDim2.new(1, 0, 0, 10)
	bar.Position = UDim2.new(0, 0, 0, 11)
	bar.BackgroundColor3 = Color3.fromRGB(38, 44, 54)
	bar.BorderColor3 = Color3.fromRGB(75, 84, 98)
	bar.BorderSizePixel = 1
	bar.Text = ""
	bar.AutoButtonColor = false
	bar.ZIndex = 15
	bar.Parent = holder

	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(65, 130, 235)
	fill.BorderSizePixel = 0
	fill.ZIndex = 16
	fill.Parent = bar

	local function refresh()
		local v = getter()
		local ratio = math.clamp((v - minVal) / (maxVal - minVal), 0, 1)
		fill.Size = UDim2.new(ratio, 0, 1, 0)
		top.Text = string.format("%s  %.2f / %.0f", labelText, v, maxVal)
	end

	local function applyFromX(posX)
		local rel = math.clamp((posX - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
		local raw = minVal + rel * (maxVal - minVal)
		local snapped = math.floor((raw / step) + 0.5) * step
		setter(math.clamp(snapped, minVal, maxVal))
		refresh()
	end

	local dragging = false
	bar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			applyFromX(input.Position.X)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			applyFromX(input.Position.X)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	refresh()
end

local flyAnchor = nil

local function resetFlyState()
	flyAnchor = nil
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if hum then
		hum.PlatformStand = false
	end
	if root then
		root.Anchored = false
		root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
	end
end

local function resetNoclipState()
	local char = LocalPlayer.Character
	if char then
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = true
			end
		end
	end
end

local function clearESPState()
	for _, player in ipairs(Players:GetPlayers()) do
		if player.Character then
			local highlight = player.Character:FindFirstChild("RedESPHighlight")
			if highlight then
				highlight:Destroy()
			end
		end
	end
end

makeSection(LeftCol, "Combat Toggles")
makeToggle(LeftCol, "Aimbot Head", function() return State.Aimbot end, function(v) State.Aimbot = v end)
makeSlider(LeftCol, "Aim Speed", 0.05, 1, 0.05, function() return State.AimSpeed end, function(v) State.AimSpeed = v end)
makeToggle(LeftCol, "Silent Aim", function() return State.SilentAim end, function(v) State.SilentAim = v end)
makeSlider(LeftCol, "Silent Hit Chance", 0.1, 1, 0.05, function() return State.SilentHitChance end, function(v) State.SilentHitChance = v end)
makeToggle(LeftCol, "Ragebot", function() return State.Ragebot end, function(v) State.Ragebot = v end)
makeSlider(LeftCol, "Rage Height", 3, 25, 1, function() return State.RageHeight end, function(v) State.RageHeight = v end)

makeSection(RightCol, "Movement & Visual")
makeToggle(RightCol, "Noclip", function() return State.Noclip end, function(v) State.Noclip = v end, function(v)
	if not v then
		resetNoclipState()
	end
end)
makeToggle(RightCol, "Fly 3D", function() return State.Fly end, function(v) State.Fly = v end, function(v)
	if v then
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root then
			flyAnchor = root.Position
		end
	else
		resetFlyState()
	end
end)
makeSlider(RightCol, "Fly Speed", 16, 150, 2, function() return State.FlySpeed end, function(v) State.FlySpeed = v end)
makeToggle(RightCol, "Show FOV", function() return State.ShowFOV end, function(v) State.ShowFOV = v end)
makeSlider(RightCol, "FOV Radius", 30, 500, 10, function() return State.FOVRadius end, function(v) State.FOVRadius = v end)
makeToggle(RightCol, "ESP Red", function() return State.ESP end, function(v) State.ESP = v end, function(v)
	if not v then
		clearESPState()
	end
end)

makeSection(LeftCol, "Device Select")
makeDeviceButton(LeftCol, "Mobile", "Mobile")
makeDeviceButton(LeftCol, "Computer", "Computer")
makeDeviceButton(LeftCol, "Mouse", "Mouse")
makeDeviceButton(RightCol, "Controller", "Controller")
makeDeviceButton(RightCol, "VR", "VR")
makeDeviceButton(RightCol, "None", "None")
refreshDeviceButtons()

LocalPlayer.CharacterAdded:Connect(function()
	task.wait(0.25)
	syncAllDeviceDisplays()
end)

task.spawn(function()
	while task.wait(0.4) do
		syncAllDeviceDisplays()
	end
end)

local function isEnemy(player)
	if player == LocalPlayer then
		return false
	end
	if LocalPlayer.Team and player.Team and LocalPlayer.Team == player.Team then
		return false
	end
	local char = player.Character
	if not char then
		return false
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
	return hum and hum.Health > 0 and head ~= nil
end

local function getClosestScreenHead(maxRadius)
	local cam = workspace.CurrentCamera
	if not cam then
		return nil
	end
	local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * State.FOVOffsetY)
	local bestPart = nil
	local bestDist = maxRadius

	for _, player in ipairs(Players:GetPlayers()) do
		if isEnemy(player) then
			local head = player.Character:FindFirstChild("Head") or player.Character:FindFirstChild("HumanoidRootPart")
			if head then
				local screenPos, onScreen = cam:WorldToViewportPoint(head.Position)
				if onScreen and screenPos.Z > 0 then
					local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
					if dist <= bestDist then
						bestDist = dist
						bestPart = head
					end
				end
			end
		end
	end
	return bestPart
end

local function getClosestWorldHead()
	local myChar = LocalPlayer.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if not myRoot then
		return nil
	end

	local bestHead = nil
	local bestDist = math.huge

	for _, player in ipairs(Players:GetPlayers()) do
		if isEnemy(player) then
			local root = player.Character:FindFirstChild("HumanoidRootPart")
			local head = player.Character:FindFirstChild("Head") or root
			if root and head then
				local dist = (root.Position - myRoot.Position).Magnitude
				if dist < bestDist then
					bestDist = dist
					bestHead = head
				end
			end
		end
	end
	return bestHead
end

RunService.RenderStepped:Connect(function(dt)
	pcall(function()
		local cam = workspace.CurrentCamera
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")

		if State.Noclip and char then
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") then
					part.CanCollide = false
				end
			end
		end

		if State.Fly and root and hum and cam then
			hum.PlatformStand = true
			if root.Anchored then
				root.Anchored = false
			end
			if not flyAnchor then
				flyAnchor = root.Position
			end

			local look = cam.CFrame.LookVector
			local right = cam.CFrame.RightVector
			local moveDir = Vector3.new(0, 0, 0)

			if hum.MoveDirection.Magnitude > 0.05 then
				local flatLook = Vector3.new(look.X, 0, look.Z)
				local flatRight = Vector3.new(right.X, 0, right.Z)
				if flatLook.Magnitude > 0.01 then flatLook = flatLook.Unit end
				if flatRight.Magnitude > 0.01 then flatRight = flatRight.Unit end
				moveDir = moveDir + (look * hum.MoveDirection:Dot(flatLook)) + (right * hum.MoveDirection:Dot(flatRight))
			end

			if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + look end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - look end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + right end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - right end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.E) then moveDir = moveDir + Vector3.new(0, 1, 0) end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then moveDir = moveDir - Vector3.new(0, 1, 0) end

			if moveDir.Magnitude > 0 then
				flyAnchor = flyAnchor + (moveDir.Unit * State.FlySpeed * dt)
			end

			root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
			root.CFrame = CFrame.new(flyAnchor) * root.CFrame.Rotation
		else
			flyAnchor = nil
		end

		if State.ESP then
			local redColor = Color3.fromRGB(255, 35, 35)
			for _, player in ipairs(Players:GetPlayers()) do
				if player ~= LocalPlayer and player.Character then
					local eChar = player.Character
					local eHum = eChar:FindFirstChildOfClass("Humanoid")
					local highlight = eChar:FindFirstChild("RedESPHighlight")
					if eHum and eHum.Health > 0 then
						if not highlight then
							highlight = Instance.new("Highlight")
							highlight.Name = "RedESPHighlight"
							highlight.Adornee = eChar
							highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
							highlight.FillColor = redColor
							highlight.OutlineColor = redColor
							highlight.FillTransparency = 0.35
							highlight.OutlineTransparency = 0
							highlight.Parent = eChar
						end
					elseif highlight then
						highlight:Destroy()
					end
				end
			end
		end

		FovFrame.Visible = State.ShowFOV
		if State.ShowFOV and cam then
			FovFrame.Size = UDim2.new(0, State.FOVRadius * 2, 0, State.FOVRadius * 2)
			FovFrame.Position = UDim2.new(0, cam.ViewportSize.X * 0.5, 0, cam.ViewportSize.Y * State.FOVOffsetY)
		end

		if State.Ragebot and root and cam then
			local targetHead = getClosestWorldHead()
			if targetHead then
				local abovePos = targetHead.Position + Vector3.new(0, State.RageHeight, 0)
				root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
				root.CFrame = CFrame.lookAt(abovePos, targetHead.Position)
				local goalCam = CFrame.lookAt(cam.CFrame.Position, targetHead.Position)
				cam.CFrame = cam.CFrame:Lerp(goalCam, State.RageAimSpeed)
			end
		elseif State.Aimbot and cam then
			local targetHead = getClosestScreenHead(State.FOVRadius)
			if targetHead then
				local goalCam = CFrame.lookAt(cam.CFrame.Position, targetHead.Position)
				cam.CFrame = cam.CFrame:Lerp(goalCam, State.AimSpeed)
			end
		end
	end)
end)
