--[[-----------------------------------------------------------------------------
    CharacterCentral: minimap button
    Draggable around the minimap. Clicking opens a small menu.
-------------------------------------------------------------------------------]]

local CC = HelloWorld:GetModule("CharacterCentral")
local L = LibStub("AceLocale-3.0"):GetLocale("HelloWorld")

local ICON = "Interface\\AddOns\\HelloWorld\\assets\\addon_icon_32.png"
local atan2 = math.atan2 or math.atan

local function UpdatePosition(button)
  local angle = math.rad(HelloWorld.db.profile.charCentral.minimapAngle)
  local radius = (Minimap:GetWidth() / 2) + 5
  button:ClearAllPoints()
  button:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
end

local function OnDragUpdate(button)
  local mx, my = Minimap:GetCenter()
  local scale = Minimap:GetEffectiveScale()
  local cx, cy = GetCursorPosition()
  HelloWorld.db.profile.charCentral.minimapAngle = math.deg(atan2(cy / scale - my, cx / scale - mx))
  UpdatePosition(button)
end

function CC:ShowMenu(button)
  if MenuUtil and MenuUtil.CreateContextMenu then
    MenuUtil.CreateContextMenu(button, function(_, root)
      root:CreateTitle("Hello World")
      root:CreateButton(L["characterCentral"], function()
        self:OpenWindow()
      end)
    end)
  elseif EasyMenu then
    self.menuFrame = self.menuFrame or CreateFrame("Frame", "HelloWorldCharCentralMenu", UIParent, "UIDropDownMenuTemplate")
    EasyMenu({
      { text = "Hello World", isTitle = true, notCheckable = true },
      { text = L["characterCentral"], notCheckable = true, func = function() self:OpenWindow() end },
    }, self.menuFrame, "cursor", 0, 0, "MENU")
  else
    self:OpenWindow()
  end
end

function CC:ShowMinimapButton()
  if not self.minimapButton then
    local button = CreateFrame("Button", "HelloWorldCharCentralButton", Minimap)
    button:SetSize(31, 31)
    button:SetFrameStrata("MEDIUM")
    button:SetFrameLevel(8)
    button:RegisterForClicks("AnyUp")
    button:RegisterForDrag("LeftButton")
    button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    local icon = button:CreateTexture(nil, "BACKGROUND")
    icon:SetTexture(ICON)
    icon:SetSize(20, 20)
    icon:SetPoint("CENTER", 0, 0)

    local border = button:CreateTexture(nil, "OVERLAY")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    border:SetSize(53, 53)
    border:SetPoint("TOPLEFT")

    button:SetScript("OnClick", function(self)
      CC:ShowMenu(self)
    end)
    button:SetScript("OnDragStart", function(self)
      self:SetScript("OnUpdate", OnDragUpdate)
    end)
    button:SetScript("OnDragStop", function(self)
      self:SetScript("OnUpdate", nil)
    end)
    button:SetScript("OnEnter", function(self)
      GameTooltip:SetOwner(self, "ANCHOR_LEFT")
      GameTooltip:SetText(L["characterCentral"])
      GameTooltip:AddLine(L["minimapTooltip"], 1, 1, 1)
      GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function()
      GameTooltip:Hide()
    end)

    self.minimapButton = button
  end

  UpdatePosition(self.minimapButton)
  self.minimapButton:Show()
end

function CC:HideMinimapButton()
  if self.minimapButton then
    self.minimapButton:Hide()
  end
end
