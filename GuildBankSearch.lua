-- GuildBankSearch: a search bar for Turtle WoW's guild bank.
--
-- The guild bank is Turtle's own window (Interface\FrameXML\Turtle_GuildBankUI in the client patch), driven by
-- the global GuildBank table. It loads the items of every tab when the bank opens, so the search can count the
-- matches on all tabs, not only the one on screen. Items that don't match are dimmed; every tab button shows its
-- number of matches and fades out when it has none.
--
-- Plain Lua 5.0 and the stock 1.12 API, no ClassicAPI needed. With GW2_UI's guild bank skin the box takes GW2's
-- search box look.

if not (GuildBank and GuildBankFrame and GuildBankFrameSlots) then return end

local MAX_TABS = 5
local MAX_SLOTS = 98
local DIM_ALPHA = 0.25      -- items that don't match
local EMPTY_TAB_ALPHA = 0.4 -- tab buttons without a match
local RECHECK = 0.5         -- seconds between refreshes while a search is active (item names load late)

local query = ""
local dirty = false
local elapsed = 0
local styled = false
local badges = {}

local function ItemName(item)
	if not item or not item.itemID or item.itemID == 0 or item.guid == 0 then return nil end
	-- random-suffix items ("... of the Bear") carry their full name, the rest come from the item cache
	if item.nameIfSuffix and item.nameIfSuffix ~= "0" and item.nameIfSuffix ~= "" then
		return item.nameIfSuffix
	end
	return (GetItemInfo(item.itemID))
end

local function Matches(item)
	local name = ItemName(item)
	return name ~= nil and string.find(string.lower(name), query, 1, true) ~= nil
end

local function Badge(button)
	local badge = badges[button]
	if not badge then
		badge = button:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
		badge:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -2, 2)
		badge:SetTextColor(0.3, 1, 0.3)
		badges[button] = badge
	end
	return badge
end

local function Refresh()
	dirty = false
	elapsed = 0
	local active = query ~= "" and GuildBankFrameSlots:IsVisible()
	local items = GuildBank.items or {}

	local current = items[GuildBank.currentTab] or {}
	for slot = 1, MAX_SLOTS do
		local frame = getglobal("GuildBankFrameItem" .. slot)
		if frame then
			if active and not Matches(current[slot]) then
				frame:SetAlpha(DIM_ALPHA)
			else
				frame:SetAlpha(1)
			end
		end
	end

	local numTabs = GuildBank.tabs and GuildBank.tabs.numTabs or 0
	for tab = 1, MAX_TABS do
		local button = getglobal("GuildBankFrameGuildTab" .. tab)
		if button then
			local badge = Badge(button)
			if active and tab <= numTabs then
				local count = 0
				for _, item in pairs(items[tab] or {}) do
					if Matches(item) then count = count + 1 end
				end
				badge:SetText(count > 0 and count or "")
				button:SetAlpha(count > 0 and 1 or EMPTY_TAB_ALPHA)
			else
				badge:SetText("")
				button:SetAlpha(1)
			end
		end
	end
end

---------------------------------------------------------------------------------------------------
-- the box: on the tab title row, left of the title; a child of the slots so it hides with the logs
---------------------------------------------------------------------------------------------------
local box = CreateFrame("EditBox", "GuildBankSearchBox", GuildBankFrameSlots, "InputBoxTemplate")
box:SetWidth(170)
box:SetHeight(20)
box:SetPoint("TOPLEFT", GuildBankFrame, "TOPLEFT", 44, -41)
box:SetAutoFocus(false)
box:SetMaxLetters(60)
box:SetFrameLevel(GuildBankFrameSlots:GetFrameLevel() + 5)

local placeholder = box:CreateFontString(nil, "ARTWORK", "GameFontDisable")
placeholder:SetPoint("LEFT", box, "LEFT", 2, 0)
placeholder:SetText(SEARCH or "Search")

box:SetScript("OnTextChanged", function()
	local text = string.lower(box:GetText() or "")
	text = string.gsub(text, "^%s+", "")
	text = string.gsub(text, "%s+$", "")
	if not styled then
		if box:GetText() == "" then placeholder:Show() else placeholder:Hide() end
	end
	if text ~= query then
		query = text
		dirty = true
	end
end)
box:SetScript("OnEnterPressed", function() box:ClearFocus() end)
box:SetScript("OnEscapePressed", function() box:ClearFocus() end)
box:SetScript("OnEditFocusGained", function()
	box:HighlightText()
	if not styled then placeholder:Hide() end
end)
box:SetScript("OnEditFocusLost", function()
	box:HighlightText(0, 0)
	if not styled and box:GetText() == "" then placeholder:Show() end
end)

-- GW2_UI skins the bank when its bags module is on; the box then gets GW2's search box (icon, clear button)
local function Style()
	styled = true
	local GW = GW2_ADDON
	if not (GuildBankFrame.gwVanillaSkinned and GW and GW.SkinBagSearchBox) then
		styled = false
		return
	end
	local name = box:GetName()
	box.Left = getglobal(name .. "Left")
	box.Right = getglobal(name .. "Right")
	box.Middle = getglobal(name .. "Middle")
	if pcall(GW.SkinBagSearchBox, box) then
		placeholder:Hide()
		box:SetHeight(24)
		box:SetPoint("TOPLEFT", GuildBankFrame, "TOPLEFT", 40, -38)
	else
		styled = false
	end
end

---------------------------------------------------------------------------------------------------
-- refresh: next frame after the bank redraws a slot, and every RECHECK seconds while searching
---------------------------------------------------------------------------------------------------
local driver = CreateFrame("Frame", nil, GuildBankFrame)
local styleChecked = false
driver:SetScript("OnUpdate", function()
	if not styleChecked then
		styleChecked = true
		Style()
	end
	elapsed = elapsed + (arg1 or 0)
	if dirty or (query ~= "" and elapsed >= RECHECK) then
		Refresh()
	end
end)

local updateSlot = GuildBank.UpdateSlot
GuildBank.UpdateSlot = function(self, tab, slot, item, noAnimation)
	updateSlot(self, tab, slot, item, noAnimation)
	if query ~= "" then dirty = true end
end

-- a closed bank opens without a search next time
local onHide = GuildBankFrame_OnHide
GuildBankFrame_OnHide = function()
	if onHide then onHide() end
	box:ClearFocus()
	box:SetText("")
	query = ""
	Refresh()
end

-- for tests and macros
GuildBankSearch = {
	SetQuery = function(text) box:SetText(text or "") end,
	Refresh = Refresh,
	Matches = function(item) return Matches(item) end,
}
