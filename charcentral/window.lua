--[[-----------------------------------------------------------------------------
    CharacterCentral: window
    Tree (faction > realm) on the left, character table on the right and a
    small detail window for a single character.
-------------------------------------------------------------------------------]]

local CC = HelloWorld:GetModule("CharacterCentral")
local L = LibStub("AceLocale-3.0"):GetLocale("HelloWorld")
local AceGUI = LibStub("AceGUI-3.0")

local SEP = "\001" -- path separator used by AceGUI TreeGroup

-- Table columns; widths are relative and add up to just below 1.
local COLUMNS = {
  { key = "name", label = "name", width = 0.12 },
  { key = "level", label = "level", width = 0.06 },
  { key = "class", label = "class", width = 0.09 },
  { key = "race", label = "race", width = 0.09 },
  { key = "faction", label = "faction", width = 0.08 },
  { key = "realm", label = "realm", width = 0.12 },
  { key = "guild", label = "guild", width = 0.11 },
  { key = "xp", label = "xp", width = 0.08 },
  { key = "gearScore", label = "gearScore", width = 0.11 },
  { key = "lastPlayed", label = "lastPlayed", width = 0.12 },
}

local sortKey, sortAscending = "name", true
-- Classes and races the user switched off in the dropdowns; empty = all shown.
local hiddenClasses = {}
local hiddenRaces = {}
local NO_RACE = "?" -- characters recorded before the race was stored

local ICON_SHEET = "Interface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES"

local DEFAULT_FONT = "Default"
local BUILTIN_FONTS = {
  ["Friz Quadrata"] = "Fonts\\FRIZQT__.TTF",
  ["Arial Narrow"] = "Fonts\\ARIALN.TTF",
  ["Skurri"] = "Fonts\\skurri.ttf",
  ["Morpheus"] = "Fonts\\MORPHEUS.TTF",
  ["Fira Code"] = "Interface\\AddOns\\HelloWorld\\assets\\fonts\\FiraCode-Regular.ttf",
}

-- Fonts registered with LibSharedMedia (e.g. FiraCode from a SharedMedia
-- addon) are offered too when that library is loaded.
local function FontPaths()
  local paths = {}
  for name, path in pairs(BUILTIN_FONTS) do
    paths[name] = path
  end
  local lsm = LibStub("LibSharedMedia-3.0", true)
  if lsm then
    for name, path in pairs(lsm:HashTable("font")) do
      paths[name] = path
    end
  end
  return paths
end

function CC:GetFontList()
  local list = { [DEFAULT_FONT] = L["fontDefault"] }
  for name in pairs(FontPaths()) do
    list[name] = name
  end
  return list
end

-- Applies the configured font and size to an AceGUI label; `extra` enlarges
-- the size for emphasized text. "Default" uses the standard UI font.
local function ApplyFont(label, extra)
  local settings = HelloWorld.db.profile.charCentral
  local path = settings.font ~= DEFAULT_FONT and FontPaths()[settings.font] or STANDARD_TEXT_FONT
  label:SetFont(path, settings.fontSize + extra, "")
end

-- Rebuilds an open window so a changed font takes effect immediately.
function CC:RefreshWindows()
  if self.frame then
    self:CloseWindows()
    self:OpenWindow()
  end
end

local function ClassIcon(classFile, size)
  local coords = classFile and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[classFile]
  if not coords then
    return ""
  end
  return string.format(
    "|T%s:%d:%d:0:0:256:256:%d:%d:%d:%d|t ",
    ICON_SHEET, size, size,
    coords[1] * 256, coords[2] * 256, coords[3] * 256, coords[4] * 256
  )
end

local function ClassName(classFile)
  local name = classFile and LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[classFile]
  return name or classFile or "-"
end

local function ColorizeClass(text, classFile)
  local color = classFile and RAID_CLASS_COLORS and RAID_CLASS_COLORS[classFile]
  if color then
    return color:WrapTextInColorCode(text)
  end
  return text
end

local function FactionText(faction)
  if faction == "Alliance" then
    return FACTION_ALLIANCE or faction
  elseif faction == "Horde" then
    return FACTION_HORDE or faction
  end
  return L["neutral"]
end

local function XpPercent(rec)
  if rec.xp and rec.xpMax and rec.xpMax > 0 then
    return rec.xp / rec.xpMax * 100
  end
end

local function CellText(rec, key)
  if key == "name" then
    return ClassIcon(rec.class, 16) .. rec.name
  elseif key == "xp" then
    local percent = XpPercent(rec)
    return percent and string.format("%.1f%%", percent) or "-"
  elseif key == "class" then
    return ColorizeClass(ClassName(rec.class), rec.class)
  elseif key == "race" then
    return rec.raceName or "-"
  elseif key == "faction" then
    return FactionText(rec.faction)
  elseif key == "guild" then
    return rec.guild or "-"
  elseif key == "gearScore" then
    if not rec.gearScore or rec.gearScore <= 0 then
      return "-"
    end
    local text = string.format("%.1f", rec.gearScore)
    if rec.gearScoreOverall then
      text = text .. string.format(" (%.1f)", rec.gearScoreOverall)
    end
    return text
  elseif key == "lastPlayed" then
    return rec.lastPlayed and date("%Y-%m-%d %H:%M", rec.lastPlayed) or "-"
  end
  return rec[key] or "-"
end

local function XpDetailText(rec)
  local percent = XpPercent(rec)
  if not percent then
    return "-"
  end
  return string.format("%s / %s (%.1f%%)", BreakUpLargeNumbers(rec.xp), BreakUpLargeNumbers(rec.xpMax), percent)
end

local function SortValue(rec, key)
  if key == "class" then
    return ClassName(rec.class):lower()
  elseif key == "race" then
    return (rec.raceName or ""):lower()
  elseif key == "xp" then
    return XpPercent(rec) or -1
  end
  local value = rec[key]
  if type(value) == "string" then
    return value:lower()
  end
  return value or (key == "guild" and "" or 0)
end

local function SortCharacters(list)
  table.sort(list, function(a, b)
    local va, vb = SortValue(a, sortKey), SortValue(b, sortKey)
    if va == vb then
      return a.name < b.name
    end
    if sortAscending then
      return va < vb
    end
    return va > vb
  end)
end

-- Keeps a window inside the screen: it cannot be dragged over the edge and
-- cannot be resized larger than the screen.
local function KeepOnScreen(widget, minWidth, minHeight)
  local frame = widget.frame
  local maxWidth, maxHeight = UIParent:GetSize()
  frame:SetClampedToScreen(true)
  if frame.SetResizeBounds then
    frame:SetResizeBounds(minWidth, minHeight, maxWidth, maxHeight)
  else
    frame:SetMinResize(minWidth, minHeight)
    frame:SetMaxResize(maxWidth, maxHeight)
  end
  widget:SetWidth(math.min(widget.frame:GetWidth(), maxWidth))
  widget:SetHeight(math.min(widget.frame:GetHeight(), maxHeight))
end

function CC:CloseWindows()
  if self.detailFrame then
    AceGUI:Release(self.detailFrame)
    self.detailFrame = nil
  end
  if self.frame then
    AceGUI:Release(self.frame)
    self.frame = nil
    self.tree = nil
  end
end

function CC:OpenDetail(rec)
  if self.detailFrame then
    AceGUI:Release(self.detailFrame)
  end

  local frame = AceGUI:Create("Frame")
  frame:SetTitle(rec.name)
  frame:SetStatusText("")
  frame:SetWidth(320)
  frame:SetHeight(280)
  KeepOnScreen(frame, 320, 260)
  frame:SetLayout("List")
  frame:SetCallback("OnClose", function(widget)
    AceGUI:Release(widget)
    self.detailFrame = nil
  end)

  local name = ClassIcon(rec.class, 18) .. ColorizeClass(rec.name, rec.class)

  local lines = {
    { L["name"], name },
    { L["level"], CellText(rec, "level") },
    { L["class"], CellText(rec, "class") },
    { L["race"], CellText(rec, "race") },
    { L["guild"], rec.guild or L["noGuild"] },
    { L["gearScore"], CellText(rec, "gearScore") },
    { L["xp"], XpDetailText(rec) },
  }
  for _, line in ipairs(lines) do
    local label = AceGUI:Create("Label")
    label:SetFullWidth(true)
    ApplyFont(label, 2)
    label:SetText(line[1] .. ": " .. line[2])
    frame:AddChild(label)
  end

  self.detailFrame = frame
end

function CC:ShowCharacterTable(container, faction, realm)
  container:ReleaseChildren()
  container:SetLayout("Flow")

  -- Class filter; only the table below is rebuilt so the dropdown stays open.
  local tableGroup = AceGUI:Create("SimpleGroup")
  tableGroup:SetFullWidth(true)
  tableGroup:SetFullHeight(true)
  tableGroup:SetLayout("Fill")

  local classList, order = {}, {}
  for classFile in pairs(LOCALIZED_CLASS_NAMES_MALE) do
    classList[classFile] = ClassIcon(classFile, 14) .. ClassName(classFile)
    order[#order + 1] = classFile
  end
  table.sort(order, function(a, b)
    return ClassName(a) < ClassName(b)
  end)

  local dropdown = AceGUI:Create("Dropdown")
  dropdown:SetLabel(L["classFilter"])
  dropdown:SetMultiselect(true)
  dropdown:SetList(classList, order)
  for _, classFile in ipairs(order) do
    dropdown:SetItemValue(classFile, not hiddenClasses[classFile])
  end
  dropdown:SetCallback("OnValueChanged", function(_, _, classFile, checked)
    hiddenClasses[classFile] = not checked or nil
    self:FillCharacterTable(tableGroup, faction, realm)
  end)
  container:AddChild(dropdown)

  -- Only races of recorded characters are offered.
  local raceList, raceOrder = {}, {}
  for _, rec in ipairs(self:GetCharacters(faction, realm)) do
    local key = rec.race or NO_RACE
    if not raceList[key] then
      raceList[key] = rec.raceName or "-"
      raceOrder[#raceOrder + 1] = key
    end
  end
  table.sort(raceOrder, function(a, b)
    return raceList[a] < raceList[b]
  end)

  local raceDropdown = AceGUI:Create("Dropdown")
  raceDropdown:SetLabel(L["raceFilter"])
  raceDropdown:SetMultiselect(true)
  raceDropdown:SetList(raceList, raceOrder)
  for _, key in ipairs(raceOrder) do
    raceDropdown:SetItemValue(key, not hiddenRaces[key])
  end
  raceDropdown:SetCallback("OnValueChanged", function(_, _, key, checked)
    hiddenRaces[key] = not checked or nil
    self:FillCharacterTable(tableGroup, faction, realm)
  end)
  container:AddChild(raceDropdown)
  container:AddChild(tableGroup)

  self:FillCharacterTable(tableGroup, faction, realm)
end

function CC:FillCharacterTable(tableGroup, faction, realm)
  tableGroup:ReleaseChildren()

  local scroll = AceGUI:Create("ScrollFrame")
  scroll:SetLayout("List")
  tableGroup:AddChild(scroll)

  local header = AceGUI:Create("SimpleGroup")
  header:SetFullWidth(true)
  header:SetLayout("Flow")
  scroll:AddChild(header)
  for _, column in ipairs(COLUMNS) do
    local cell = AceGUI:Create("InteractiveLabel")
    cell:SetRelativeWidth(column.width)
    local text = "|cffffd100" .. L[column.label] .. "|r"
    if column.key == sortKey then
      text = text .. (sortAscending and " ^" or " v")
    end
    ApplyFont(cell, 0)
    cell:SetText(text)
    cell:SetCallback("OnClick", function()
      if sortKey == column.key then
        sortAscending = not sortAscending
      else
        sortKey, sortAscending = column.key, true
      end
      self:FillCharacterTable(tableGroup, faction, realm)
    end)
    header:AddChild(cell)
  end

  local list = {}
  for _, rec in ipairs(self:GetCharacters(faction, realm)) do
    if not hiddenClasses[rec.class] and not hiddenRaces[rec.race or NO_RACE] then
      list[#list + 1] = rec
    end
  end
  SortCharacters(list)

  if #list == 0 then
    local empty = AceGUI:Create("Label")
    empty:SetFullWidth(true)
    empty:SetText(L["noCharacters"])
    scroll:AddChild(empty)
    return
  end

  local currentName, currentRealm = self:GetCharacterName(), self:GetRealm()
  for _, rec in ipairs(list) do
    local row = AceGUI:Create("SimpleGroup")
    row:SetFullWidth(true)
    row:SetLayout("Flow")
    scroll:AddChild(row)
    for _, column in ipairs(COLUMNS) do
      local cell = AceGUI:Create("InteractiveLabel")
      cell:SetRelativeWidth(column.width)
      ApplyFont(cell, 0)
      local text = CellText(rec, column.key)
      if column.key == "name" and rec.name == currentName and rec.realm == currentRealm then
        text = "|cff33ff33" .. text .. "|r"
      end
      cell:SetText(text)
      cell:SetCallback("OnClick", function()
        self:OpenDetail(rec)
      end)
      row:AddChild(cell)
    end
  end
end

local function BuildTree(treeData)
  local tree = { { value = "all", text = L["allCharacters"] } }

  local factions = {}
  for faction in pairs(treeData) do
    factions[#factions + 1] = faction
  end
  table.sort(factions)

  for _, faction in ipairs(factions) do
    local realms = {}
    for realm in pairs(treeData[faction]) do
      realms[#realms + 1] = realm
    end
    table.sort(realms)

    local children = {}
    for _, realm in ipairs(realms) do
      children[#children + 1] = {
        value = realm,
        text = string.format("%s (%d)", realm, treeData[faction][realm]),
      }
    end
    tree[#tree + 1] = { value = faction, text = FactionText(faction), children = children }
  end
  return tree
end

function CC:OpenWindow()
  if self.frame then
    return
  end

  local frame = AceGUI:Create("Frame")
  frame:SetTitle(L["characterCentral"])
  frame:SetStatusText(L["statusNote"])
  frame:SetWidth(820)
  frame:SetHeight(500)
  KeepOnScreen(frame, 600, 300)
  frame:SetLayout("Fill")
  frame:SetCallback("OnClose", function()
    self:CloseWindows()
  end)

  local tree = AceGUI:Create("TreeGroup")
  tree:SetLayout("Fill")
  tree:SetTree(BuildTree(self:GetTreeData()))
  tree:SetCallback("OnGroupSelected", function(widget, _, group)
    local faction, realm = strsplit(SEP, group)
    if faction == "all" then
      faction = nil
    end
    self:ShowCharacterTable(widget, faction, realm)
  end)
  frame:AddChild(tree)
  tree:SelectByValue("all")

  self.frame = frame
  self.tree = tree
end

function CC:ToggleWindow()
  if self.frame then
    self:CloseWindows()
  else
    self:OpenWindow()
  end
end
