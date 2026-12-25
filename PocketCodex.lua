-- Pocket Codex: read the Codex of Legends without standing at the book.
--
-- The server only sends the codex when the book is clicked, and addons cannot ask for it. So each time the
-- book is opened this saves everything it sent, and /codex shows the saved pages in a small text-only
-- window (Mini.lua).

local _, PC = ...

local CATEGORY_LEGENDARY, CATEGORY_UNIQUE = 1, 2
local NUM_EFFECTS, NUM_TYPES = 6, 7      -- positions in GetCodexEntryInfo's results
local NUM_DAMAGES, NUM_STATS = 10, 11    -- positions in GetCodexEntryItemStats' results

function PC.Print(text)
	DEFAULT_CHAT_FRAME:AddMessage("|cffffd100Pocket Codex:|r " .. text)
end
local Print = PC.Print

function PC.GetCodex()
	return PocketCodexDB[GetRealmName()]
end

local function Pack(...)
	return { n = select("#", ...), ... }
end

-- Saving --------------------------------------------------------------------------------------------------

local function ReadList(getter, category, id, count)
	local list = {}
	for index = 1, count or 0 do
		list[index] = Pack(getter(category, id, index))
	end
	return list
end

local function ReadEntry(category, id)
	local info = Pack(GetCodexEntryInfo(category, id))
	local entry = {
		info = info,
		effects = ReadList(GetCodexEntryEffect, category, id, info[NUM_EFFECTS]),
		types = ReadList(GetCodexEntryType, category, id, info[NUM_TYPES]),
	}
	if category == CATEGORY_UNIQUE then
		local itemStats = Pack(GetCodexEntryItemStats(category, id))
		entry.itemStats = itemStats
		entry.damages = ReadList(GetCodexEntryDamage, category, id, itemStats[NUM_DAMAGES])
		entry.stats = ReadList(GetCodexEntryStat, category, id, itemStats[NUM_STATS])
	end
	return entry
end

local function ReadUntilNil(getter)
	local list = {}
	while true do
		local values = Pack(getter(#list + 1))
		if values[1] == nil then
			return list
		end
		list[#list + 1] = values
	end
end

local function SaveCodex()
	local info = Pack(GetCodexInfo())
	local counts = { [CATEGORY_LEGENDARY] = info[1] or 0, [CATEGORY_UNIQUE] = info[2] or 0 }
	if counts[CATEGORY_LEGENDARY] + counts[CATEGORY_UNIQUE] == 0 then
		return
	end

	local codex = {
		savedAt = time(),
		info = info,
		catalysts = ReadUntilNil(GetCodexCatalyst),
		itemTypes = ReadUntilNil(GetCodexItemType),
		entries = {},
	}
	for category, count in ipairs(counts) do
		codex.entries[category] = {}
		for id = 1, count do
			codex.entries[category][id] = ReadEntry(category, id)
		end
	end

	-- What has been discovered differs per realm.
	local realm = GetRealmName()
	if not PocketCodexDB[realm] then
		Print("codex saved. Type |cffffd100/codex|r to read it anywhere.")
	end
	PocketCodexDB[realm] = codex
	PC.RefreshMini()
end

-- Showing -------------------------------------------------------------------------------------------------

function PC.Toggle()
	if PC.HideMini() then
		return
	end
	if PC.GetCodex() then
		PC.ShowMini()
	else
		Print("nothing saved yet. Click the Codex of Legends once, then it opens anywhere.")
	end
end

SLASH_POCKETCODEX1 = "/codex"
SlashCmdList["POCKETCODEX"] = function(text)
	text = strlower(strtrim(text or ""))
	if text == "" then
		PC.Toggle()
	elseif text == "minimap" then
		PocketCodexSettings.hideMinimap = not PocketCodexSettings.hideMinimap
		PC.UpdateMinimapButton()
		Print(PocketCodexSettings.hideMinimap and "minimap button hidden. Type /codex minimap to bring it back." or "minimap button shown.")
	else
		Print("/codex opens or closes the codex, and /codex minimap shows or hides the minimap button.")
	end
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("HOT_CODEX_OPEN")
events:SetScript("OnEvent", function(_, event, name)
	if event == "HOT_CODEX_OPEN" then
		SaveCodex()
	elseif name == "PocketCodex" then
		PocketCodexDB = PocketCodexDB or {}
		PocketCodexSettings = PocketCodexSettings or {}
		PC.UpdateMinimapButton()
	end
end)
