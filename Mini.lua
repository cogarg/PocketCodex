-- The small text-only codex window. It reads the saved codex directly and uses no book art or item icons.
local _, PC = ...

local WIDTH, HEIGHT = 460, 338
local LIST_WIDTH = 165
local ROW_HEIGHT = 14
local ROW_COUNT = 17
local TOP = -70
local BODY_HEIGHT = ROW_COUNT * ROW_HEIGHT
local DETAIL_WIDTH = WIDTH - LIST_WIDTH - 40
local INDEX_PER_FRAME = 15
local FILTER_WIDTH = 78
local MENU_ROWS, MENU_COLUMN_WIDTH = 16, 150

local LEGENDARY, ARTIFACT = 1, 2
local TAB_NAMES = { "Legendaries", "Artifacts" }

local LABEL, GREY, GOLD, GREEN = "|cffffd100", "|cff808080", "|cffffd100", "|cff1eff00"

-- Texts ---------------------------------------------------------------------------------------------------

-- Inventory type -> slot name, and other words the search finds it by.
local SLOTS = {
	[1] = { INVTYPE_HEAD, "helm helmet" }, [2] = { INVTYPE_NECK, "necklace amulet jewelry" },
	[3] = { INVTYPE_SHOULDER, "shoulders" }, [5] = { INVTYPE_CHEST, "robe" }, [20] = { INVTYPE_CHEST, "robe" },
	[6] = { INVTYPE_WAIST, "belt" }, [7] = { INVTYPE_LEGS, "pants" }, [8] = { INVTYPE_FEET, "boots" },
	[9] = { INVTYPE_WRIST, "bracers" }, [10] = { INVTYPE_HAND, "gloves" }, [11] = { INVTYPE_FINGER, "ring jewelry" },
	[12] = { INVTYPE_TRINKET, "" }, [16] = { INVTYPE_CLOAK, "cloak cape" }, [13] = { INVTYPE_WEAPON, "1h weapon" },
	[21] = { INVTYPE_WEAPONMAINHAND, "mh weapon" }, [17] = { INVTYPE_2HWEAPON, "2h weapon" },
	[14] = { INVTYPE_WEAPONOFFHAND, "oh shield" }, [22] = { INVTYPE_WEAPONOFFHAND, "oh" }, [23] = { INVTYPE_WEAPONOFFHAND, "oh held" },
	[15] = { INVTYPE_RANGED, "weapon" }, [25] = { INVTYPE_RANGED, "weapon" }, [26] = { INVTYPE_RANGED, "weapon" },
	[28] = { INVTYPE_RELIC, "" },
}

local ITEM_TYPES = {
	[2] = {
		[0] = "Axe", [1] = "Axe", [2] = "Bow", [3] = "Gun", [4] = "Mace", [5] = "Mace", [6] = "Polearm", [7] = "Sword",
		[8] = "Sword", [10] = "Staff", [13] = "Fist Weapon", [15] = "Dagger", [16] = "Thrown", [18] = "Crossbow",
		[19] = "Wand", [20] = "Fishing Pole",
	},
	[4] = {
		[1] = "Cloth", [2] = "Leather", [3] = "Mail", [4] = "Plate", [6] = "Shield", [7] = "Libram", [8] = "Idol",
		[9] = "Totem", [10] = "Sigil",
	},
}
local SLOT_ORDER = {
	INVTYPE_HEAD, INVTYPE_NECK, INVTYPE_SHOULDER, INVTYPE_CLOAK, INVTYPE_CHEST, INVTYPE_WRIST, INVTYPE_HAND, INVTYPE_WAIST,
	INVTYPE_LEGS, INVTYPE_FEET, INVTYPE_FINGER, INVTYPE_TRINKET, INVTYPE_WEAPON, INVTYPE_WEAPONMAINHAND, INVTYPE_2HWEAPON,
	INVTYPE_WEAPONOFFHAND, INVTYPE_RANGED, INVTYPE_RELIC,
}
local TYPE_ORDER = {
	"Cloth", "Leather", "Mail", "Plate", "Shield", "Axe", "Bow", "Crossbow", "Dagger", "Fist Weapon", "Gun", "Mace",
	"Polearm", "Staff", "Sword", "Thrown", "Wand", "Fishing Pole", "Idol", "Libram", "Sigil", "Totem",
}
local CLASS_NAMES = { [2] = "Any weapon", [4] = "Any armor or jewelry" }

local TRIGGERS = { [0] = ITEM_SPELL_TRIGGER_ONUSE, [1] = ITEM_SPELL_TRIGGER_ONEQUIP, [2] = ITEM_SPELL_TRIGGER_ONPROC }

local TRIGGER_NAMES = { [0] = "Use", [1] = "Equip", [2] = "Chance on hit" }

local SOURCES = { { 4, "Time Warping only" }, { 2, "Essences only" }, { 1, "Crafting only" }, { 32, "Drops only" } }
local DEFAULT_SOURCE = "Drops and crafting"

-- The same filters as HoT's window. Filters without an order list what the codex holds, by name.
local FILTERS = {
	{ key = "slots", text = "Slot", order = SLOT_ORDER, selected = {} },
	{ key = "types", text = "Type", order = TYPE_ORDER, selected = {} },
	{ key = "catalysts", text = "Catalyst", category = LEGENDARY, selected = {} },
	{ key = "stats", text = "Stat", category = ARTIFACT, selected = {} },
	{ key = "triggers", text = "Effect", order = { "Equip", "Use", "Chance on hit" }, selected = {} },
	{ key = "sources", text = "Source", category = LEGENDARY, selected = {},
		order = { DEFAULT_SOURCE, "Drops only", "Crafting only", "Essences only", "Time Warping only" } },
}
local slotFilter, typeFilter = FILTERS[1], FILTERS[2]

-- Stat id -> the ITEM_MOD_... text it uses. 49 and up are HoT's own.
local STATS = {
	[0] = "MANA", [1] = "HEALTH", [3] = "AGILITY", [4] = "STRENGTH", [5] = "INTELLECT", [6] = "SPIRIT", [7] = "STAMINA",
	[12] = "DEFENSE_SKILL_RATING", [13] = "DODGE_RATING", [14] = "PARRY_RATING", [15] = "BLOCK_RATING",
	[16] = "HIT_MELEE_RATING", [17] = "HIT_RANGED_RATING", [18] = "HIT_SPELL_RATING", [19] = "CRIT_MELEE_RATING",
	[20] = "CRIT_RANGED_RATING", [21] = "CRIT_SPELL_RATING", [22] = "HIT_TAKEN_MELEE_RATING",
	[23] = "HIT_TAKEN_RANGED_RATING", [24] = "HIT_TAKEN_SPELL_RATING", [25] = "CRIT_TAKEN_MELEE_RATING",
	[26] = "CRIT_TAKEN_RANGED_RATING", [27] = "CRIT_TAKEN_SPELL_RATING", [28] = "HASTE_MELEE_RATING",
	[29] = "HASTE_RANGED_RATING", [30] = "HASTE_SPELL_RATING", [31] = "HIT_RATING", [32] = "CRIT_RATING",
	[33] = "HIT_TAKEN_RATING", [34] = "CRIT_TAKEN_RATING", [36] = "HASTE_RATING", [37] = "EXPERTISE_RATING",
	[38] = "ATTACK_POWER", [39] = "RANGED_ATTACK_POWER", [41] = "SPELL_HEALING_DONE", [42] = "SPELL_DAMAGE_DONE",
	[43] = "MANA_REGENERATION", [44] = "ARMOR_PENETRATION_RATING", [45] = "SPELL_POWER", [46] = "HEALTH_REGEN",
	[47] = "SPELL_PENETRATION", [48] = "BLOCK_VALUE", [49] = "MAGIC_FIND", [50] = "LEECH", [51] = "MANA_LEECH",
	[52] = "CRIT_DAMAGE", [53] = "CRIT_HEALING", [54] = "FOCUS", [55] = "PCT_FOCUS", [56] = "PCT_ATK_POWER",
	[57] = "PCT_SPELL_DMG", [58] = "PCT_HEALING", [59] = "PCT_STR", [60] = "PCT_AGI", [61] = "PCT_STAM", [62] = "PCT_INT",
	[63] = "PCT_SPI", [64] = "PCT_ALL_STAT", [65] = "PCT_RED_PHYS", [66] = "PCT_RED_MAGIC", [67] = "WEP_DMG_FLAT",
	[68] = "WEP_DMG_PCT", [69] = "ARMOR_PCT", [70] = "ADDITONAL_SOCKET", [71] = "MOVEMENT_SPEED", [72] = "POTION_EFFECT",
	[73] = "ALL_PRIMARY_STAT", [74] = "THORNS",
}
local STAT_TEXTS = { [35] = "%c%d Resilience Rating", [5006] = "%c%d Random Resistance" }
for school = 2, 7 do
	STAT_TEXTS[4998 + school] = "%c%d " .. (_G["DAMAGE_SCHOOL" .. school] or "") .. " Resistance"
end

local SOCKETS = {
	[1] = EMPTY_SOCKET_META, [2] = EMPTY_SOCKET_RED, [4] = EMPTY_SOCKET_YELLOW, [6] = EMPTY_SOCKET_MAJOR,
	[8] = EMPTY_SOCKET_BLUE, [10] = EMPTY_SOCKET_MINOR, [12] = EMPTY_SOCKET_FATIGUE,
}

local function Plain(text)
	text = gsub(text or "", "|c%x%x%x%x%x%x%x%x", "")
	text = gsub(text, "|r", "")
	text = gsub(text, "|n", "\n")
	return strtrim((gsub(text, "\r", "")))
end

local function Searchable(text)
	text = gsub(strlower(Plain(text)), "'", "")
	return " " .. gsub(text, "[^%w\128-\255]+", " ") .. " "
end

local function Range(low, high)
	return low == high and tostring(low) or low .. " to " .. high
end

local function StatTemplate(stat)
	return STAT_TEXTS[stat] or (STATS[stat] and _G["ITEM_MOD_" .. STATS[stat]])
end

local STAT_NAMES = { [43] = "Mana Regeneration", [46] = "Health Regeneration" }
local function StatName(stat)
	if not STAT_NAMES[stat] then
		local name = gsub(StatTemplate(stat), "%%c ?", "")
		name = gsub(name, "%%d", "")
		STAT_NAMES[stat] = strtrim((gsub(name, "%%%%", "")))
	end
	return STAT_NAMES[stat]
end

local function StatText(stat, low, high)
	local text = StatTemplate(stat)
	if not text then
		return nil
	end
	local signed = (low >= 0 and "+" or "") .. low
	if low ~= high then
		signed = signed .. " to " .. (low < 0 and high > 0 and "+" or "") .. high
	end
	text = gsub(text, "%%c ?%%d", signed)
	text = gsub(text, "%%d", Range(low, high))
	return (gsub(text, "%%%%", "%%"))
end

-- Reading the saved codex ---------------------------------------------------------------------------------

-- Slot names, type names and extra search words of an entry. A legendary that fits every armor or weapon type
-- says so instead of listing them all.
local function DescribeTypes(saved, palette)
	local seen, counts = {}, {}
	local anySlot, anyType = false, false
	for _, values in ipairs(saved.types) do
		local class, subClass, inventoryType = values[1], values[2], values[3]
		local key = class .. ":" .. subClass .. ":" .. inventoryType
		if not seen[key] then
			seen[key] = true
			counts[class] = (counts[class] or 0) + 1
		end
		anySlot = anySlot or inventoryType == -1
		anyType = anyType or class == -1 or (subClass == -1 and ITEM_TYPES[class] ~= nil)
	end

	local slots, types, words, used, pairings = {}, {}, {}, {}, {}
	local function Add(list, name)
		if name and not used[name] then
			used[name] = true
			tinsert(list, name)
		end
	end

	local full = {}
	for class, name in pairs(CLASS_NAMES) do
		if (palette[class] or 0) > 0 and (counts[class] or 0) >= palette[class] then
			full[class] = true
			Add(slots, name)
		end
	end
	for _, values in ipairs(saved.types) do
		local class, subClass, inventoryType = values[1], values[2], values[3]
		local slot = SLOTS[inventoryType]
		local typeName = ITEM_TYPES[class] and inventoryType ~= 16 and ITEM_TYPES[class][subClass]
		if slot then
			tinsert(words, slot[1] .. " " .. slot[2])
			if not full[class] then
				Add(slots, slot[1])
			end
		end
		if typeName then
			tinsert(words, typeName)
			Add(types, typeName)
		end
		-- A missing slot or type in a pairing means any.
		tinsert(pairings, {
			slot = slot and slot[1] or (inventoryType ~= -1 and "none" or nil),
			type = typeName or (subClass ~= -1 and "none" or nil),
		})
	end

	local all = full[2] and full[4]
	return (anySlot or all) and "Any slot" or table.concat(slots, ", "),
		(anyType or all) and "Any" or full[2] and CLASS_NAMES[2] or table.concat(types, ", "),
		table.concat(words, " "), pairings
end

local function DescribeStats(saved, names)
	local lines = {}
	local armorMin, armorMax, blockMin, blockMax, delayMin, delayMax, socket1, socket2, socket3 = unpack(saved.itemStats, 1, saved.itemStats.n)
	local averageLow, averageHigh = 0, 0
	for index, damage in ipairs(saved.damages) do
		averageLow = averageLow + (damage[1] + damage[3]) / 2
		averageHigh = averageHigh + (damage[2] + damage[4]) / 2
		local school = damage[5] > 0 and (_G["DAMAGE_SCHOOL" .. (damage[5] + 1)] or "") .. " " or ""
		local low = Range(math.floor(damage[1]), math.floor(damage[2]))
		local high = Range(math.ceil(damage[3]), math.ceil(damage[4]))
		if strfind(low .. high, "to") then
			low, high = "(" .. low .. ")", "(" .. high .. ")"
		end
		tinsert(lines, (index > 1 and "+" or "") .. low .. " - " .. high .. " " .. school .. "Damage")
	end
	if delayMin > 0 then
		local speed = SPEED .. " " .. Range(format("%.2f", delayMin / 1000), format("%.2f", delayMax / 1000))
		if delayMin == delayMax then
			local dps = Range(format("%.1f", averageLow * 1000 / delayMin), format("%.1f", averageHigh * 1000 / delayMin))
			speed = speed .. "  (" .. dps .. " damage per second)"
		end
		tinsert(lines, speed)
	end
	if armorMax > 0 then
		tinsert(lines, Range(armorMin, armorMax) .. " Armor")
	end
	if blockMax > 0 then
		tinsert(lines, Range(blockMin, blockMax) .. " Block")
	end
	for _, stat in ipairs(saved.stats) do
		if stat[2] ~= 0 or stat[3] ~= 0 then
			local text = StatText(stat[1], stat[2], stat[3])
			if text then
				names[StatName(stat[1])] = true
				tinsert(lines, text)
			end
		end
	end
	for _, socket in ipairs({ socket1, socket2, socket3 }) do
		if socket > 0 then
			tinsert(lines, SOCKETS[socket] or EMPTY_SOCKET_NO_COLOR)
		end
	end
	return lines
end

local function LevelText(minimum, maximum)
	if minimum > 0 and maximum > 0 then
		return Range(minimum, maximum)
	elseif minimum > 0 then
		return minimum .. " or higher"
	elseif maximum > 0 then
		return "Up to " .. maximum
	end
	return ""
end

local function DescribeEntry(category, saved, codex, palette)
	local name, quality, _, sourceFlags, catalystMask, _, _, minLevel, maxLevel, finder, findTime, flavor, undiscovered = unpack(saved.info, 1, saved.info.n)
	if name == "" and saved.effects[1] then
		name = GetSpellNameById(saved.effects[1][1]) or ""
	end

	local entry = { quality = quality, unknown = undiscovered, effects = saved.effects, facts = {}, statLines = {}, catalysts = {}, stats = {}, triggers = {}, sources = {} }
	entry.name = name ~= "" and name or (undiscovered and "???" or UNKNOWN)
	entry.flavor = Plain(flavor)

	for _, effect in ipairs(saved.effects) do
		if TRIGGER_NAMES[effect[2]] then
			entry.triggers[TRIGGER_NAMES[effect[2]]] = true
		end
	end

	local slots, types, words, pairings = DescribeTypes(saved, palette)
	entry.pairings = pairings
	local function Fact(label, text)
		if text ~= "" then
			tinsert(entry.facts, { label, text })
		end
	end
	if slots == "" and category == ARTIFACT then
		slots = saved.types[1] and saved.types[1][1] == 0 and "Consumable" or "Miscellaneous"
		words = words .. " " .. slots
	end
	Fact("Slot", slots)
	Fact("Type", types)
	Fact("Item level", LevelText(minLevel, maxLevel))

	if category == LEGENDARY then
		local source = DEFAULT_SOURCE
		for _, info in ipairs(SOURCES) do
			if bit.band(sourceFlags, info[1]) ~= 0 then
				source = info[2]
				break
			end
		end
		Fact("Source", source)
		entry.sources[source] = true

		local catalysts = {}
		for index, values in ipairs(codex.catalysts) do
			if bit.band(catalystMask, bit.lshift(1, index - 1)) ~= 0 then
				tinsert(catalysts, values[1])
				entry.catalysts[values[1]] = true
				words = words .. " " .. values[1]
			end
		end
		sort(catalysts)
		Fact("Catalysts", #catalysts > 0 and #catalysts == #codex.catalysts and "Any" or table.concat(catalysts, ", "))
	else
		entry.statLines = DescribeStats(saved, entry.stats)
	end

	if finder ~= "" then
		entry.finder = "First discovered by " .. finder .. " on " .. date("%d %B %Y", findTime)
	end

	local pieces = { entry.name, words, entry.flavor, finder }
	for _, fact in ipairs(entry.facts) do
		tinsert(pieces, fact[2])
	end
	for _, line in ipairs(entry.statLines) do
		tinsert(pieces, line)
	end
	entry.search = Searchable(table.concat(pieces, " "))
	return entry
end

-- The window ----------------------------------------------------------------------------------------------

local main, searchBox, listBar, detailBar, detailScroll, detailChild, detailText
local rows, tabs, filterButtons = {}, {}, {}
local menu, menuRows = nil, {}
local searchTerms = {}
local loaded                       -- the saved codex the lists below were made from
local lists = { {}, {} }
local totals = { 0, 0 }
local indexQueue = {}              -- entries whose effect texts are not searchable yet
local visible = {}
local activeTab = LEGENDARY
local selected

local function Load(codex)
	if loaded == codex then
		return
	end
	loaded = codex
	selected = nil
	wipe(indexQueue)

	local palette = {}
	for _, values in ipairs(codex.itemTypes) do
		palette[values[1]] = (palette[values[1]] or 0) + 1
	end

	for category = LEGENDARY, ARTIFACT do
		local list, found = {}, 0
		for _, saved in ipairs(codex.entries[category]) do
			local entry = DescribeEntry(category, saved, codex, palette)
			tinsert(list, entry)
			tinsert(indexQueue, entry)
			if not entry.unknown then
				found = found + 1
			end
		end
		sort(list, function(a, b)
			if not a.unknown ~= not b.unknown then
				return not a.unknown
			end
			return a.name < b.name
		end)
		list.found = found
		lists[category] = list
		-- The server only says how many are still hidden; that number includes the undiscovered ones listed.
		totals[category] = found + math.max(codex.info[category + 2] or 0, #list - found)
	end
end

local function ColoredName(entry)
	if entry.unknown then
		return GREY .. entry.name .. "|r"
	end
	local color = ITEM_QUALITY_COLORS[entry.quality] or ITEM_QUALITY_COLORS[5]
	return format("|cff%02x%02x%02x%s|r", color.r * 255, color.g * 255, color.b * 255, entry.name)
end

local function DetailText(entry)
	local lines = { ColoredName(entry) }
	if entry.unknown then
		tinsert(lines, GREY .. "Undiscovered|r")
	end
	if entry.flavor ~= "" then
		tinsert(lines, GREY .. "\"" .. entry.flavor .. "\"|r")
	end
	tinsert(lines, " ")
	for _, fact in ipairs(entry.facts) do
		tinsert(lines, LABEL .. fact[1] .. ":|r " .. fact[2])
	end
	if #entry.statLines > 0 then
		tinsert(lines, " ")
		for _, line in ipairs(entry.statLines) do
			tinsert(lines, line)
		end
	end
	for _, effect in ipairs(entry.effects) do
		local description = Plain(GetSpellDescription(effect[1]))
		if description ~= "" then
			local trigger = TRIGGERS[effect[2]]
			tinsert(lines, " ")
			tinsert(lines, GREEN .. (trigger and trigger .. " " or "") .. description .. "|r")
		end
	end
	if entry.finder then
		tinsert(lines, " ")
		tinsert(lines, GREY .. entry.finder .. "|r")
	end
	return table.concat(lines, "\n")
end

local function SetBarMaximum(bar, maximum)
	bar.maximum = maximum
	bar:SetMinMaxValues(0, maximum)
	if bar:GetValue() > maximum then
		bar:SetValue(maximum)
	end
	if maximum > 0 then
		bar:Show()
	else
		bar:Hide()
	end
end

local function RefreshRows()
	local offset = math.floor(listBar:GetValue() + 0.5)
	for index, row in ipairs(rows) do
		local entry = visible[index + offset]
		row.entry = entry
		if entry then
			row.text:SetText(ColoredName(entry))
			if entry == selected then
				row:LockHighlight()
			else
				row:UnlockHighlight()
			end
			row:Show()
		else
			row:Hide()
		end
	end
end

local function RefreshDetail()
	if selected then
		detailText:SetText(DetailText(selected))
	elseif #visible == 0 then
		detailText:SetText(GREY .. "Nothing in the codex matches.|r")
	else
		detailText:SetText(GREY .. "Pick an entry on the left.|r")
	end
	local height = detailText:GetHeight()
	detailChild:SetHeight(math.max(1, height))
	SetBarMaximum(detailBar, math.max(0, math.ceil(height - BODY_HEIGHT)))
end

local function CloseMenu()
	if menu then
		menu:Hide()
	end
end

local function Select(entry)
	selected = entry
	detailBar:SetValue(0)
	RefreshRows()
	RefreshDetail()
end

local function IsShown(filter)
	return not filter.category or filter.category == activeTab
end

local function IsFiltering()
	for _, filter in ipairs(FILTERS) do
		if IsShown(filter) and next(filter.selected) then
			return true
		end
	end
	return false
end

-- Slot and type go together: Head and Plate finds plate helmets, not anything with a head and a plate version.
local function MatchesPairing(entry, slots, types)
	for _, pairing in ipairs(entry.pairings) do
		if (not next(slots) or not pairing.slot or slots[pairing.slot]) and (not next(types) or not pairing.type or types[pairing.type]) then
			return true
		end
	end
	return false
end

-- With testFilter, answers as if testValue were the only thing picked in that filter (for the menu's counts).
local function Matches(entry, testFilter, testValue)
	for _, term in ipairs(searchTerms) do
		local found = strfind(entry.search, term.text, 1, true) ~= nil
		if found == term.exclude then
			return false
		end
	end

	local function Picked(filter)
		return filter == testFilter and { [testValue] = true } or filter.selected
	end
	local slots, types = Picked(slotFilter), Picked(typeFilter)
	if (next(slots) or next(types)) and not MatchesPairing(entry, slots, types) then
		return false
	end
	for index = 3, #FILTERS do
		local filter = FILTERS[index]
		local picked = Picked(filter)
		if IsShown(filter) and next(picked) then
			local found = false
			for value in pairs(picked) do
				found = found or entry[filter.key][value]
			end
			if not found then
				return false
			end
		end
	end
	return true
end

local function RefreshFilters()
	local position = 0
	for index, button in ipairs(filterButtons) do
		local filter = FILTERS[index]
		if IsShown(filter) then
			local count = 0
			for _ in pairs(filter.selected) do
				count = count + 1
			end
			if count == 0 then
				button.text:SetText(filter.text)
			elseif count == 1 then
				button.text:SetText(GOLD .. next(filter.selected) .. "|r")
			else
				button.text:SetText(GOLD .. filter.text .. " (" .. count .. ")|r")
			end
			button:ClearAllPoints()
			button:SetPoint("TOPLEFT", 10 + position * (FILTER_WIDTH + 2), -48)
			button:Show()
			position = position + 1
		else
			button:Hide()
		end
	end
	if IsFiltering() then
		main.clear:Show()
	else
		main.clear:Hide()
	end
end

local function RefreshList(keepScroll)
	wipe(searchTerms)
	for word in string.gmatch(searchBox:GetText(), "%S+") do
		local text = gsub(Searchable(word), "%s+$", "")
		if text ~= "" then
			tinsert(searchTerms, { text = text, exclude = strsub(word, 1, 1) == "-" })
		end
	end

	wipe(visible)
	local stillVisible = false
	for _, entry in ipairs(lists[activeTab]) do
		if Matches(entry) then
			tinsert(visible, entry)
			stillVisible = stillVisible or entry == selected
		end
	end

	local narrowed = #searchTerms > 0 or IsFiltering()
	if narrowed then
		main.count:SetText(#visible == 1 and "1 match" or #visible .. " matches")
	else
		main.count:SetText(lists[activeTab].found .. " of " .. totals[activeTab] .. " found")
	end
	for index, tab in ipairs(tabs) do
		tab.text:SetText((index == activeTab and GOLD or GREY) .. TAB_NAMES[index] .. "|r")
	end
	RefreshFilters()

	SetBarMaximum(listBar, math.max(0, #visible - ROW_COUNT))
	if not keepScroll then
		listBar:SetValue(0)
	end
	if stillVisible then
		RefreshRows()
		RefreshDetail()
	else
		Select(narrowed and visible[1] or nil)
	end
end

-- Effect texts are added to the search a few at a time, so opening the window doesn't freeze the game.
local function IndexSome()
	if #indexQueue == 0 then
		return
	end
	for _ = 1, math.min(INDEX_PER_FRAME, #indexQueue) do
		local entry = tremove(indexQueue)
		for _, effect in ipairs(entry.effects) do
			entry.search = entry.search .. Searchable(GetSpellDescription(effect[1]))
		end
	end
	if #indexQueue == 0 and searchBox:GetText() ~= "" then
		RefreshList(true)
	end
end

local function TextButton(parent, width, onClick)
	local button = CreateFrame("Button", nil, parent)
	button:SetWidth(width)
	button:SetHeight(16)
	button.text = button:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	button.text:SetAllPoints()
	button.text:SetJustifyH("LEFT")
	button:SetScript("OnClick", onClick)
	return button
end

local function Bar(parent, onValueChanged)
	local bar = CreateFrame("Slider", nil, parent)
	bar:SetOrientation("VERTICAL")
	bar:SetWidth(6)
	bar:SetHeight(BODY_HEIGHT)
	bar:SetMinMaxValues(0, 0)
	bar:SetValueStep(1)
	local thumb = bar:CreateTexture(nil, "ARTWORK")
	thumb:SetTexture(0.5, 0.5, 0.5, 0.8)
	thumb:SetWidth(6)
	thumb:SetHeight(30)
	bar:SetThumbTexture(thumb)
	bar:SetValue(0)
	bar:SetScript("OnValueChanged", onValueChanged)
	return bar
end

local function ScrollWith(frame, bar, step)
	frame:EnableMouseWheel(true)
	frame:SetScript("OnMouseWheel", function(_, delta)
		bar:SetValue(math.max(0, math.min(bar.maximum or 0, bar:GetValue() - delta * step)))
	end)
end

local function SetBackground(frame, red, green, blue, alpha)
	frame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
	frame:SetBackdropColor(red, green, blue, alpha)
	frame:SetBackdropBorderColor(0.3, 0.3, 0.3, 1)
end

local function FilterValues(filter)
	if filter.order then
		return filter.order
	end
	local values, seen = {}, {}
	for _, entry in ipairs(lists[activeTab]) do
		for value in pairs(entry[filter.key]) do
			if not seen[value] then
				seen[value] = true
				tinsert(values, value)
			end
		end
	end
	sort(values)
	return values
end

local FillMenu
function FillMenu()
	local filter = menu.filter
	local shown = 0
	local function Add(text, onClick)
		shown = shown + 1
		local row = menuRows[shown]
		if not row then
			row = TextButton(menu, MENU_COLUMN_WIDTH - 10, function(self)
				self.onClick()
				RefreshList()
				FillMenu()
			end)
			row:SetHeight(ROW_HEIGHT)
			row:SetPoint("TOPLEFT", 8 + math.floor((shown - 1) / MENU_ROWS) * MENU_COLUMN_WIDTH, -6 - ((shown - 1) % MENU_ROWS) * ROW_HEIGHT)
			local highlight = row:CreateTexture(nil, "HIGHLIGHT")
			highlight:SetTexture(1, 1, 1, 0.12)
			highlight:SetAllPoints()
			menuRows[shown] = row
		end
		row.text:SetText(text)
		row.onClick = onClick
		row:Show()
	end

	for _, value in ipairs(FilterValues(filter)) do
		local count = 0
		for _, entry in ipairs(lists[activeTab]) do
			if Matches(entry, filter, value) then
				count = count + 1
			end
		end
		local picked = filter.selected[value]
		if count > 0 or picked then
			Add((picked and GOLD .. "x " .. value .. "|r " or value .. " ") .. GREY .. count .. "|r", function()
				filter.selected[value] = not picked or nil
			end)
		end
	end
	if next(filter.selected) then
		Add(GREY .. "Clear|r", function()
			wipe(filter.selected)
		end)
	elseif shown == 0 then
		Add(GREY .. "Nothing to pick from|r", function() end)
	end

	for index = shown + 1, #menuRows do
		menuRows[index]:Hide()
	end
	menu:SetWidth(math.ceil(shown / MENU_ROWS) * MENU_COLUMN_WIDTH + 6)
	menu:SetHeight(math.min(shown, MENU_ROWS) * ROW_HEIGHT + 12)
end

local function ToggleMenu(button, filter)
	searchBox:ClearFocus()
	if menu:IsShown() and menu.filter == filter then
		menu:Hide()
		return
	end
	menu.filter = filter
	FillMenu()
	menu:ClearAllPoints()
	menu:SetPoint("TOPLEFT", button, "BOTTOMLEFT", -4, 0)
	menu:Show()
end

local function Build()
	main = CreateFrame("Frame", "PocketCodexMiniFrame", UIParent)
	main:Hide()
	main:SetWidth(WIDTH)
	main:SetHeight(HEIGHT)
	main:SetFrameStrata("HIGH")
	main:SetToplevel(true)
	main:SetClampedToScreen(true)
	main:EnableMouse(true)
	main:SetMovable(true)
	main:RegisterForDrag("LeftButton")
	main:SetScript("OnMouseDown", CloseMenu)
	main:SetScript("OnDragStart", main.StartMoving)
	main:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		local point, _, relativePoint, x, y = self:GetPoint()
		PocketCodexSettings.miniPosition = { point, relativePoint, x, y }
	end)
	local position = PocketCodexSettings.miniPosition
	if position then
		main:SetPoint(position[1], UIParent, position[2], position[3], position[4])
	else
		main:SetPoint("CENTER")
	end
	SetBackground(main, 0.05, 0.05, 0.05, 0.92)

	for index in ipairs(TAB_NAMES) do
		tabs[index] = TextButton(main, 70, function()
			if activeTab ~= index then
				activeTab = index
				CloseMenu()
				selected = nil
				RefreshList()
			end
		end)
		tabs[index]:SetPoint("TOPLEFT", 10 + (index - 1) * 76, -7)
	end

	local close = TextButton(main, 12, function()
		main:Hide()
	end)
	close:SetPoint("TOPRIGHT", -6, -7)
	close.text:SetText("X")
	main.count = main:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
	main.count:SetPoint("RIGHT", close, "LEFT", -12, 0)

	searchBox = CreateFrame("EditBox", nil, main)
	searchBox:SetWidth(WIDTH - 20)
	searchBox:SetHeight(18)
	searchBox:SetPoint("TOPLEFT", 10, -27)
	searchBox:SetFontObject(GameFontHighlightSmall)
	searchBox:SetTextInsets(5, 5, 0, 0)
	searchBox:SetAutoFocus(false)
	searchBox:SetMaxLetters(120)
	SetBackground(searchBox, 0, 0, 0, 0.6)
	local hint = searchBox:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
	hint:SetPoint("LEFT", 5, 0)
	hint:SetText("Search names, slots, types, stats and effects. -word leaves matches out.")
	searchBox:SetScript("OnTextChanged", function(self)
		if self:GetText() == "" then
			hint:Show()
		else
			hint:Hide()
		end
		CloseMenu()
		RefreshList()
	end)
	searchBox:SetScript("OnEscapePressed", searchBox.ClearFocus)
	searchBox:SetScript("OnEnterPressed", searchBox.ClearFocus)

	for index, filter in ipairs(FILTERS) do
		local button = TextButton(main, FILTER_WIDTH, function(self)
			ToggleMenu(self, filter)
		end)
		SetBackground(button, 0.15, 0.15, 0.15, 0.8)
		button.text:ClearAllPoints()
		button.text:SetPoint("TOPLEFT", 4, 0)
		button.text:SetPoint("BOTTOMRIGHT", -2, 0)
		filterButtons[index] = button
	end
	main.clear = TextButton(main, 34, function()
		for _, filter in ipairs(FILTERS) do
			wipe(filter.selected)
		end
		CloseMenu()
		RefreshList()
	end)
	main.clear:SetPoint("TOPRIGHT", -4, -48)
	main.clear.text:SetText("Clear")

	menu = CreateFrame("Frame", nil, main)
	menu:Hide()
	menu:SetFrameStrata("DIALOG")
	menu:SetClampedToScreen(true)
	menu:EnableMouse(true)
	SetBackground(menu, 0.08, 0.08, 0.08, 1)

	local list = CreateFrame("Frame", nil, main)
	list:SetWidth(LIST_WIDTH)
	list:SetHeight(BODY_HEIGHT)
	list:SetPoint("TOPLEFT", 10, TOP)
	for index = 1, ROW_COUNT do
		local row = TextButton(list, LIST_WIDTH - 10, function(self)
			searchBox:ClearFocus()
			CloseMenu()
			Select(self.entry)
		end)
		row:SetHeight(ROW_HEIGHT)
		row:SetPoint("TOPLEFT", 0, -(index - 1) * ROW_HEIGHT)
		local highlight = row:CreateTexture(nil, "HIGHLIGHT")
		highlight:SetTexture(1, 1, 1, 0.12)
		highlight:SetAllPoints()
		row:SetHighlightTexture(highlight)
		rows[index] = row
	end
	listBar = Bar(list, RefreshRows)
	listBar:SetPoint("TOPRIGHT", 0, 0)
	ScrollWith(list, listBar, 3)

	detailScroll = CreateFrame("ScrollFrame", nil, main)
	detailScroll:SetWidth(DETAIL_WIDTH)
	detailScroll:SetHeight(BODY_HEIGHT)
	detailScroll:SetPoint("TOPLEFT", list, "TOPRIGHT", 10, 0)
	detailChild = CreateFrame("Frame", nil, detailScroll)
	detailChild:SetWidth(DETAIL_WIDTH)
	detailChild:SetHeight(1)
	detailScroll:SetScrollChild(detailChild)
	detailText = detailChild:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	detailText:SetPoint("TOPLEFT")
	detailText:SetWidth(DETAIL_WIDTH)
	detailText:SetJustifyH("LEFT")
	detailText:SetJustifyV("TOP")
	detailText:SetSpacing(2)
	detailBar = Bar(main, function(_, value)
		detailScroll:SetVerticalScroll(value)
	end)
	detailBar:SetPoint("TOPLEFT", detailScroll, "TOPRIGHT", 4, 0)
	ScrollWith(detailScroll, detailBar, 28)

	main.saved = main:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
	main.saved:SetPoint("BOTTOMLEFT", 10, 8)

	main:SetScript("OnUpdate", IndexSome)
	main:SetScript("OnHide", function()
		CloseMenu()
		searchBox:ClearFocus()
	end)
	tinsert(UISpecialFrames, "PocketCodexMiniFrame")
end

function PC.ShowMini()
	if not main then
		Build()
	end
	local codex = PC.GetCodex()
	Load(codex)
	main.saved:SetText("Saved " .. date("%d %B %Y, %H:%M", codex.savedAt) .. ". Click the book to update.")
	RefreshList(true)
	main:Show()
end

-- Returns whether the window was open.
function PC.HideMini()
	if main and main:IsShown() then
		main:Hide()
		return true
	end
	return false
end

function PC.RefreshMini()
	if main and main:IsShown() then
		PC.ShowMini()
	end
end
