local LAUNCH_STACK_PATH = "/InGame/LaunchBar/ButtonStack"
local LAUNCH_BACKING_PATH = "/InGame/LaunchBar/LaunchBacking"
local LAUNCH_TILE_PATH = "/InGame/LaunchBar/LaunchBackingTile"
local LAUNCH_SHADOW_PATH = "/InGame/LaunchBar/LaunchBarDropShadow"

local m_launchAttached = false

local function Log(message)
	print("[UnitStack3] " .. message)
end

local function ReadLimit()
	local row = GameInfo.GlobalParameters["PLOT_UNIT_LIMIT"]
	return row and tonumber(row.Value)
end

local function ReadStackFlags()
	local marked, total = 0, 0
	for unit in GameInfo.Units() do
		total = total + 1
		if unit.Stackable == true or unit.Stackable == 1 then
			marked = marked + 1
		end
	end
	return marked, total
end

local function RefreshPanel()
	-- 旧档缺少此键时 GetValue 可能不返回任何值，先赋值再转换。
	local presetValue = GameConfiguration.GetValue("US3_PRESET")
	local preset = tonumber(presetValue)
	local force = GameConfiguration.GetValue("US3_FORCE_STACK")
	local requested = force == true or force == 1 or force == "1"
	local hasPreset = preset ~= nil and preset > 0
	local unknown = Locale.Lookup("LOC_US3_UNKNOWN")
	Controls.PresetValue:SetText(hasPreset and tostring(preset) or Locale.Lookup("LOC_US3_FILE"))

	local ok, limit = pcall(ReadLimit)
	if not ok then
		Log("PLOT_UNIT_LIMIT: " .. tostring(limit))
		limit = nil
	end
	Controls.LimitValue:SetText(limit and tostring(limit) or unknown)

	local flagsOK, marked, total = pcall(ReadStackFlags)
	if not flagsOK then Log("Units.Stackable: " .. tostring(marked)) end
	Controls.StackValue:SetText(flagsOK and (marked .. " / " .. total) or unknown)

	local status = "LOC_US3_NEXT_GAME"
	if not limit or not flagsOK or total == 0 then
		status = "LOC_US3_INCOMPLETE"
	elseif (hasPreset and preset ~= limit) or (requested and marked ~= total) then
		status = "LOC_US3_MISMATCH"
	end
	Controls.StatusLabel:SetText(Locale.Lookup(status))
end

local function ClosePanel()
	Controls.US3Panel:SetHide(true)
	ContextPtr:SetHide(true)
end

local function OnLaunchClicked()
	if not ContextPtr:IsHidden() and not Controls.US3Panel:IsHidden() then
		ClosePanel()
		return
	end
	-- InGame 默认隐藏模组上下文，只有入口挂在可见的 LaunchBar 下。
	ContextPtr:SetHide(false)
	Controls.US3Panel:SetHide(false)
	RefreshPanel()
end

local function OnInputHandler(input)
	if not ContextPtr:IsHidden() and input:GetMessageType() == KeyEvents.KeyUp
		and input:GetKey() == Keys.VK_ESCAPE then
		ClosePanel()
		return true
	end
	return false
end

-- 与原生 LaunchBar.lua 的 RealizeBacking 保持一致。
local function ResizeLaunchBar(stack)
	stack:CalculateSize()
	stack:ReprocessAnchoring()
	local stackW = stack:GetSizeX()

	local backing = ContextPtr:LookUpControl(LAUNCH_BACKING_PATH)
	local tile = ContextPtr:LookUpControl(LAUNCH_TILE_PATH)
	local shadow = ContextPtr:LookUpControl(LAUNCH_SHADOW_PATH)

	if backing then backing:SetSizeX(stackW + 116) end
	if tile then tile:SetSizeX(math.max(0, stackW - 20)) end
	if shadow then shadow:SetSizeX(stackW) end
	LuaEvents.LaunchBar_Resize(stackW)
end

local function AttachLaunchButton()
	if m_launchAttached then return true end

	local btn = Controls.US3LaunchButton
	if btn == nil then return false end

	local stack = ContextPtr:LookUpControl(LAUNCH_STACK_PATH)
	if stack == nil then
		Log("未找到 LaunchBar ButtonStack，稍后重试")
		return false
	end

	btn:ChangeParent(stack)
	btn:RegisterCallback(Mouse.eLClick, OnLaunchClicked)
	btn:RegisterCallback(Mouse.eMouseEnter, function()
		UI.PlaySound("Main_Menu_Mouse_Over")
	end)

	btn:SetHide(false)
	m_launchAttached = true
	ResizeLaunchBar(stack)
	Log("入口按钮已挂到 LaunchBar 最右侧")
	return true
end

local function OnInit()
	ClosePanel()
	AttachLaunchButton()
end

local function OnShutdown()
	Events.LoadScreenClose.Remove(AttachLaunchButton)
	local stack = ContextPtr:LookUpControl(LAUNCH_STACK_PATH)
	if m_launchAttached and stack then
		stack:DestroyChild(Controls.US3LaunchButton)
		m_launchAttached = false
		ResizeLaunchBar(stack)
	end
end

Controls.CloseButton:RegisterCallback(Mouse.eLClick, ClosePanel)
Events.LoadScreenClose.Add(AttachLaunchButton)
ContextPtr:SetInitHandler(OnInit)
ContextPtr:SetInputHandler(OnInputHandler, true)
ContextPtr:SetShutdown(OnShutdown)
