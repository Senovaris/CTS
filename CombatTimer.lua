local ADDON_NAME, CT = ...

timer = CreateFrame("Frame", "CombatTimer", UIParent, "BackdropTemplate")
timer:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
timer:SetMovable(true)
timer:EnableMouse(false)
timer:RegisterForDrag("LeftButton")
timer:SetClampedToScreen(true)

if not timer.NineSlice then
	timer:SetBackdrop({
		bgFile = "Interface/Tooltips/UI-Tooltip-Background",
		edgeFile = "Interface/Tooltips/UI-Tooltip-Border",
		tile = true,
		tileSize = 16,
		edgeSize = 16,
		insets = { left = 2, right = 2, top = 2, bottom = 2 },
	})
	timer:SetBackdropColor(0, 0, 0, 0)
	timer:SetBackdropBorderColor(0, 0, 0, 0)
end

timerText = timer:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
timerText:SetPoint("CENTER", timer, "CENTER", 0, 0)
timerText:SetText("[0:00]")
timerText:SetTextColor(1, 1, 1, 1)
timerText:SetAlpha(0.5)
timerText:Show()

local sizeTemplate = "[00:00]"
local padding = 4

function CTS_UpdateTimerFont()
	timerText:SetFont(timerDB.font, timerDB.size, "OUTLINE, THIN")
	local currentTime = timerText:GetText()
	timerText:SetText(sizeTemplate)
	local timerWidth = timerText:GetStringWidth()
	local timerHeight = timerText:GetStringHeight()
	timer:SetSize(timerWidth + padding, timerHeight + padding)
	timerText:SetText(currentTime)
end

timer:RegisterEvent("PLAYER_REGEN_DISABLED")
timer:RegisterEvent("PLAYER_REGEN_ENABLED")
timer:RegisterEvent("PLAYER_LOGIN")

local combatStartTime

function CTS_updateVisibility()
	if combatStartTime or not timerDB.hideOutOfCombat then
		timer:Show()
	else
		timer:Hide()
	end
end

timer:SetScript("OnEvent", function(self, event)
	if event == "PLAYER_LOGIN" then
		timerDB = timerDB or {}
		if timerDB.enabled == nil then
			timerDB.enabled = true
		end
		timerDB.font = timerDB.font or "Interface\\AddOns\\CTS\\Media\\fonts\\Expressway.ttf"
		timerDB.size = timerDB.size or 14
		if timerDB.hideOutOfCombat == nil then
			timerDB.hideOutOfCombat = true
		end

		timer:ClearAllPoints()
		timer:SetPoint("CENTER", UIParent, "CENTER", timerDB.x, timerDB.y)
		CTS_UpdateTimerFont()

		local LEM = CT.LibEditMode

		if LEM then
			local function onPositionChanged(frame, layoutName, point, x, y)
				layoutName = layoutName or "Default"

				if not timerDB.layouts then
					timerDB.layouts = {}
				end
				if not timerDB.layouts[layoutName] then
					timerDB.layouts[layoutName] = {}
				end

				timerDB.layouts[layoutName].point = point
				timerDB.layouts[layoutName].x = x
				timerDB.layouts[layoutName].y = y
			end

			local defaultPosition = {
				point = "CENTER",
				x = 0,
				y = 0,
			}

			LEM:RegisterCallback("layout", function(layoutName)
				if not layoutName then
					return
				end

				if not timerDB.layouts then
					timerDB.layouts = {}
				end
				if not timerDB.layouts[layoutName] then
					timerDB.layouts[layoutName] = { point = "CENTER", x = 0, y = 0 }
				end

				timer:ClearAllPoints()
				timer:SetPoint(
					timerDB.layouts[layoutName].point or "CENTER",
					UIParent,
					timerDB.layouts[layoutName].point or "CENTER",
					timerDB.layouts[layoutName].x or 0,
					timerDB.layouts[layoutName].y or 0
				)
			end)
			LEM:AddFrame(timer, onPositionChanged, defaultPosition)
		end
		CTS_updateVisibility()
	elseif event == "PLAYER_REGEN_DISABLED" then
		combatStartTime = GetTime()
		-- timerText:Show()
		timerText:SetAlpha(1)
		timer:SetBackdropColor(0, 0, 0, 0)
		timer:SetBackdropBorderColor(0, 0, 0, 0)
		CTS_updateVisibility()
	elseif event == "PLAYER_REGEN_ENABLED" then
		combatStartTime = nil
		timerText:SetAlpha(0.5)
		CTS_updateVisibility()
	end
end)

timer:SetScript("OnUpdate", function(self, elapsed)
	if combatStartTime then
		local elapsedTime = GetTime() - combatStartTime
		local minutes = math.floor(elapsedTime / 60)
		local seconds = math.floor(elapsedTime % 60)
		timerText:SetText(string.format("[%d:%02d]", minutes, seconds))
	end
end)
