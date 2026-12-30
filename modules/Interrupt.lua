--[[
	Copyright (C) 2006-2007 Nymbia
	Copyright (C) 2010-2017 Hendrik "Nevcairiel" Leppkes < h.leppkes@gmail.com >

	This program is free software; you can redistribute it and/or modify
	it under the terms of the GNU General Public License as published by
	the Free Software Foundation; either version 2 of the License, or
	(at your option) any later version.

	This program is distributed in the hope that it will be useful,
	but WITHOUT ANY WARRANTY; without even the implied warranty of
	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
	GNU General Public License for more details.

	You should have received a copy of the GNU General Public License along
	with this program; if not, write to the Free Software Foundation, Inc.,
	51 Franklin Street, Fifth Floor, Boston, MA 02110-1301 USA.
]]
local Quartz3 = LibStub("AceAddon-3.0"):GetAddon("Quartz3")
local L = LibStub("AceLocale-3.0"):GetLocale("Quartz3")

local MODNAME = "Interrupt"
local Interrupt = Quartz3:NewModule(MODNAME)

local unitToModule = {}
local focusFrame
local db, getOptions

----------------------------
-- Upvalues
local CreateFrame = CreateFrame
local GetTime = GetTime
local type = type
local unpack = unpack
local UnitNameFromGUID = UnitNameFromGUID
local Util = Quartz3.Util

local defaults = {
	profile = {
		interruptcolor = {0,0,0},
	},
}

function Interrupt:OnInitialize()
	self.db = Quartz3.db:RegisterNamespace(MODNAME, defaults)
	db = self.db.profile

	unitToModule.player = Quartz3:GetModule("Player", true)
	unitToModule.target = Quartz3:GetModule("Target", true)
	unitToModule.focus = Quartz3:GetModule("Focus", true)

	self:SetEnabledState(Quartz3:GetModuleEnabled(MODNAME))
	Quartz3:RegisterModuleOptions(MODNAME, getOptions, L["Interrupt"])
end

function Interrupt:OnEnable()
	-- RegisterUnitEvent supports up to 2 units per frame, so use a second unit-filtered frame for focus
	self:RegisterUnitEvent("UNIT_SPELLCAST_INTERRUPTED", nil, "player", "target")
	if not focusFrame then
		focusFrame = CreateFrame("Frame")
		focusFrame:SetScript("OnEvent", function(_, event, ...)
			Interrupt:UNIT_SPELLCAST_INTERRUPTED(event, ...)
		end)
	end
	focusFrame:RegisterUnitEvent("UNIT_SPELLCAST_INTERRUPTED", "focus")
end

function Interrupt:OnDisable()
	self:UnregisterAllEvents()
	if focusFrame then
		focusFrame:UnregisterAllEvents()
	end
end

function Interrupt:ApplySettings()
	db = self.db.profile
end

-- C_Intl.ToUpper accepts secret strings from tainted code and handles non-ASCII letters; string.upper does neither.
local function UpperName(name)
	if C_Intl and C_Intl.ToUpper then
		local upper = C_Intl.ToUpper(name)
		if type(upper) == "string" then
			return upper
		end
	end
	if Util.IsSecret(name) then
		return name
	end
	return name:upper()
end

function Interrupt:UNIT_SPELLCAST_INTERRUPTED(event, unit, castGUID, spellID, interruptedBy)
	local mod = unitToModule[unit]
	if not mod or not mod:IsEnabled() or not mod.Bar then return end
	-- The payload can be secret; type() is safe on secret values.
	local sourceName
	if type(interruptedBy) == "string" and UnitNameFromGUID then
		sourceName = UnitNameFromGUID(interruptedBy)
	end
	if type(sourceName) == "string" then
		-- Use C-side SetFormattedText so secret names never throw in Lua string.format.
		mod.Bar.Text:SetFormattedText(L["INTERRUPTED (%s)"], UpperName(sourceName))
	else
		mod.Bar.Text:SetText(INTERRUPTED)
	end
	mod.Bar.Bar:SetStatusBarColor(unpack(db.interruptcolor))
	mod.Bar.stopTime = GetTime()
end

do
	local options
	function getOptions()
		options = options or {
			type = "group",
			name = L["Interrupt"],
			order = 600,
			args = {
				toggle = {
					type = "toggle",
					name = L["Enable"],
					get = function()
						return Quartz3:GetModuleEnabled(MODNAME)
					end,
					set = function(info, v)
						Quartz3:SetModuleEnabled(MODNAME, v)
					end,
					order = 100,
				},
				interruptcolor = {
					type = "color",
					name = L["Interrupt Color"],
					desc = L["Set the color the cast bar is changed to when you have a spell interrupted"],
					set = function(info, ...)
						db.interruptcolor = {...}
					end,
					get = function()
						return unpack(db.interruptcolor)
					end,
					order = 101,
				},
			},
		}
		return options
	end
end
