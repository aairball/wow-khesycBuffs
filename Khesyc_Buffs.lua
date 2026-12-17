-- ****************************************************************************************************
-- Change Log:
-- Version 1.0.261013
-- 
-- 2026-10-13
-- Updated Interface number for 12.1.5
--
-- 2026-07-17
-- Updated Interface number for 12.0.7
--
-- 2026-03-25
-- Added error handling to prevent LUA errors in PvP
--
-- 2026-01-20
-- Updated Interface number for Midnight!
--
-- 2025-12-01
-- Updated spell id for Power Word: Fortitude to use the correct icon
--
-- 2025-11-14
-- Initial build. Replaces missing buffs functionality of the Khes'yc Reminders WeakAura
-- ****************************************************************************************************

--slash commands
SLASH_KHESYCBUFF1 = "/kb";
SlashCmdList["KHESYCBUFF"] = function(msg)
	if (msg == "reset") then
		kb_xOffset = 0;
		kb_yOffset = 0;
		ReloadUI();

	else
		pcall(KhesycBuffsScan);
		KhesycBuffsRedrawDisplay();
	end
end

SLASH_RFB1 = "/rfb";
SlashCmdList["RFB"] = function(msg)
	if IsShiftKeyDown() then
		KhesycBuffsAssignBlame();
	else
		KhesycBuffsRollForBlame();
	end
end

--declarations
local addon = ...;
local addonTitle = C_AddOns.GetAddOnMetadata(addon, "Title");
local addonVersion = C_AddOns.GetAddOnMetadata(addon, "Version");

--Create event handler frame
local kb_Event = CreateFrame("frame", "kb_Event");
kb_Event:RegisterEvent("VARIABLES_LOADED");

kb_Event:SetScript("OnEvent", function(self, event, ...)
	if (event == "VARIABLES_LOADED") then
		if (kb_xOffset == nil) then kb_xOffset = 0 end
		if (kb_yOffset == nil) then kb_yOffset = 0 end
		KhesycBuffsInit();
	end
end);

local timeElapsed = 0;
kb_Event:SetScript("OnUpdate", function(self, elapsed)
	timeElapsed = timeElapsed + elapsed;
	if timeElapsed > 0.5 then
		timeElapsed = 0;
		pcall(KhesycBuffsScan);
		KhesycBuffsRedrawDisplay();
	end
end)

--Create display frame
local kb_Display = CreateFrame("Frame", nil, UIParent);
kb_Display:SetFrameStrata("BACKGROUND");
kb_Display:SetHeight(60);

--make the display frame movable...
kb_Display:SetMovable(true);
kb_Display:EnableMouse(true);
kb_Display:RegisterForDrag("LeftButton");
kb_Display:SetScript("OnDragStart", function(self)
	self:StartMoving();
end);
kb_Display:SetScript("OnDragStop", function(self)
	self:StopMovingOrSizing();
	kb_xOffset = self:GetLeft();
	kb_yOffset = self:GetBottom();
end);

--apply display texture
local t = kb_Display:CreateTexture(nil, "BACKGROUND");
t:SetTexture("Interface\\DialogFrame\\UI-DialogBox-Background");
t:SetAllPoints(kb_Display);
kb_Display.Texture = t;

local trackedBuffs = {
	[0] = {
		["class"] = "WARRIOR",
		["name"] = "Battle Shout",
		["spellId"] = 6673,
		["offset"] = 0,
		["inGroup"] = 0,
		["count"] = 0,
		["frame"] = CreateFrame("Frame", nil, kb_Display),
		["text"] = CreateFrame("Frame", nil, kb_Display):CreateFontString(nil, "BACKGROUND", "GameFontNormal")
	},
	[1] = {
		["class"] = "PRIEST",
		["name"] = "Power Word: Fortitude",
		["spellId"] = 21562,
		["offset"] = 0,
		["inGroup"] = 0,
		["count"] = 0,
		["frame"] = CreateFrame("Frame", nil, kb_Display),
		["text"] = CreateFrame("Frame", nil, kb_Display):CreateFontString(nil, "BACKGROUND", "GameFontNormal")
	},
	[2] = {
		["class"] = "SHAMAN",
		["name"] = "Skyfury",
		["spellId"] = 462854,
		["offset"] = 0,
		["inGroup"] = 0,
		["count"] = 0,
		["frame"] = CreateFrame("Frame", nil, kb_Display),
		["text"] = CreateFrame("Frame", nil, kb_Display):CreateFontString(nil, "BACKGROUND", "GameFontNormal")
	},
	[3] = {
		["class"] = "MAGE",
		["name"] = "Arcane Intellect",
		["spellId"] = 1459,
		["offset"] = 0,
		["inGroup"] = 0,
		["count"] = 0,
		["frame"] = CreateFrame("Frame", nil, kb_Display),
		["text"] = CreateFrame("Frame", nil, kb_Display):CreateFontString(nil, "BACKGROUND", "GameFontNormal")
	},
	[4] = {
		["class"] = "DRUID",
		["name"] = "Mark of the Wild",
		["spellId"] = 1126,
		["offset"] = 0,
		["inGroup"] = 0,
		["count"] = 0,
		["frame"] = CreateFrame("Frame", nil, kb_Display),
		["text"] = CreateFrame("Frame", nil, kb_Display):CreateFontString(nil, "BACKGROUND", "GameFontNormal")
	},
	[5] = {
		["class"] = "EVOKER",
		["name"] = "Blessing of the Bronze",
		["spellId"] = 364342,
		["offset"] = 0,
		["inGroup"] = 0,
		["count"] = 0,
		["frame"] = CreateFrame("Frame", nil, kb_Display),
		["text"] = CreateFrame("Frame", nil, kb_Display):CreateFontString(nil, "BACKGROUND", "GameFontNormal")
	}
};

--Initialize
function KhesycBuffsInit()
	--apply display position
	local anchor = "BOTTOMLEFT";
	if (kb_xOffset == 0 and kb_yOffset == 0) then anchor = "CENTER" end
	kb_Display:SetPoint(anchor, kb_xOffset, kb_yOffset);

	--set up buff frames
	for i = 0, #trackedBuffs do
		trackedBuffs[i]["frame"]:SetFrameStrata("BACKGROUND");
		trackedBuffs[i]["frame"]:SetHeight(50);
		trackedBuffs[i]["frame"]:SetWidth(50);

		local t = trackedBuffs[i]["frame"]:CreateTexture(nil, "BACKGROUND");
		t:SetTexture(C_Spell.GetSpellTexture(trackedBuffs[i]["spellId"]));
		t:SetAllPoints(trackedBuffs[i]["frame"]);
		trackedBuffs[i]["frame"].Texture = t;

		trackedBuffs[i]["text"] = trackedBuffs[i]["frame"]:CreateFontString(nil, "BACKGROUND", "GameFontNormal");
		trackedBuffs[i]["text"]:SetJustifyH("LEFT");
		trackedBuffs[i]["text"]:SetPoint("CENTER", 0, 0);
		trackedBuffs[i]["text"]:SetText("test");
		trackedBuffs[i]["text"]:SetFont("Fonts\\FRIZQT__.TTF", 16);
		trackedBuffs[i]["text"]:SetTextColor(1, 1, 1);
	end
end

--Make it work
function KhesycBuffsRedrawDisplay()
	local buffsCount = 0;
	local groupSize = 1;
	if (GetNumGroupMembers() > 0) then groupSize = GetNumGroupMembers() end
	for i = 0, #trackedBuffs do
		if (trackedBuffs[i]["inGroup"] == 1 and trackedBuffs[i]["count"] < groupSize) then
			buffsCount = buffsCount + 1;
			trackedBuffs[i]["offset"] = buffsCount;
		end
	end

	if (buffsCount > 0 and not UnitAffectingCombat("player")) then
		kb_Display:SetWidth(5 + (55 * buffsCount));
		for i = 0, #trackedBuffs do
			if (trackedBuffs[i]["inGroup"] == 1 and trackedBuffs[i]["count"] < groupSize) then
				local xOffset = (trackedBuffs[i]["offset"] * 5) + ((trackedBuffs[i]["offset"] - 1) * 50);
				trackedBuffs[i]["frame"]:SetPoint("BOTTOMLEFT", xOffset, 5);
				trackedBuffs[i]["text"]:SetText(trackedBuffs[i]["count"] .. "/" .. groupSize);
				trackedBuffs[i]["frame"]:Show();
			else
				trackedBuffs[i]["frame"]:Hide();
			end
		end
		kb_Display:Show();
	else
		kb_Display:Hide();
	end
end

function KhesycBuffsScan()
	local j = GetNumGroupMembers();
	if (j == 0) then j = 1 end

	for i = 0, #trackedBuffs do
		trackedBuffs[i]["inGroup"] = 0; --reset existing "inGroup" values in case someone left the group
	end

	for i = 1, j do
		local unit = {};
		local prefix = "party";
		if (IsInRaid()) then prefix = "raid" end

		unit["unitId"] = prefix .. i;
		if (prefix == "party" and i == GetNumGroupMembers()) then unit["unitId"] = "player" end
		if (GetNumGroupMembers() == 0) then unit["unitId"] = "player" end
		if (UnitIsPlayer(unit["unitId"])) then
			unit["name"], unit["realm"] = UnitName(unit["unitId"]);
			if (unit["realm"] == nil) then unit["realm"] = GetRealmName():gsub(" ", ""):gsub("-", "") end
			unit["guid"] = UnitGUID(unit["name"]);
			_, unit["class"] = UnitClass(unit["unitId"]);

			for k = 0, #trackedBuffs do
				if (unit["class"] == trackedBuffs[k]["class"]) then trackedBuffs[k]["inGroup"] = 1 end
				if (i == 1) then trackedBuffs[k]["count"] = 0 end
				if AuraUtil.FindAuraByName(trackedBuffs[k]["name"], unit["unitId"]) ~= nil then trackedBuffs[k]["count"] = trackedBuffs[k]["count"] + 1 end
			end
		end
	end
end

function KhesycBuffsRollForBlame()
	if (IsInGroup() or IsInRaid()) then
		if (IsShiftKeyDown()) then
			name, realm = UnitName("target");
			if (realm == nil) then realm = GetRealmName():gsub(" ", ""):gsub("-", "") end
			
			if (name ~= nil ) then SendChatMessage("That was " .. name .. "-" .. realm .. "'s fault! \"Randomly\" assigned, of course!", "SAY") end

		else
			local i = math.random(GetNumGroupMembers());
			SendChatMessage("That was " .. rosterNames[i][1] .. "'s fault! Randomly decided, of course!", "SAY");
			
		end
	end
end

function KhesycBuffsAssignBlame()
	if (IsInGroup() or IsInRaid()) then

	end
end