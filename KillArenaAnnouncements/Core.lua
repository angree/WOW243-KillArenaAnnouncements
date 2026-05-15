-- KillArenaAnnouncements / Core.lua
--
-- Suppresses the server-broadcast "1v1 arena match just ended." and
-- "2v2 arena match just ended." chat messages that appear every couple
-- of minutes on TBC 2.4.3 private servers (e.g. Moonwell x5).
--
-- Why this is non-trivial:
--   The message is white-colored, NOT yellow -- so it doesn't go through
--   CHAT_MSG_SYSTEM and is NOT filterable via the usual
--   ChatFrame_AddMessageEventFilter("CHAT_MSG_SYSTEM", ...) mechanism.
--   It may be delivered through a non-standard event, or even added
--   directly to chat frames by a server-side addon, bypassing event
--   filters entirely.
--
-- Strategy: hook each chat frame's :AddMessage method directly. Every
-- call to display a message passes through our wrapper; if the
-- normalized text matches our SUPPRESS table, the call is dropped before
-- the message reaches the rendering layer. Catches the spam regardless
-- of which event (or no event) delivered it.
--
-- Normalization (so spaces/case/trailing dot don't matter):
--   strip |c......|r color codes, trim whitespace, drop trailing
--   period, lowercase. So "1v1 arena match just ended" and "1v1 arena
--   match just ended." and any color-wrapped variant all match the
--   same canonical entry.
--
-- This addon has ZERO dependencies. No SavedVariables read at startup,
-- no other addon interaction. Coexists with RussianTranslator (which
-- also hooks AddMessage for its own 1v1 suppression -- the hooks chain
-- safely, each adding its own filter on top of the previous).
--
-- WoW 2.4.3 notes:
--   - Lua 5.1 sandbox, no `local x, ns = ...` (that idiom is post-3.0)
--   - Chat frame count: usually 7 (NUM_CHAT_WINDOWS) but defensive code
--     covers up to 10 just in case
--   - DEFAULT_CHAT_FRAME exists from PLAYER_LOGIN onwards
--   - Wrap diagnostic prints in pcall so a hook bug never breaks the
--     chat frame

KillArenaAnnouncementsNS = KillArenaAnnouncementsNS or {}
local ns = KillArenaAnnouncementsNS

local PREFIX = "|cffff8800[KAA]|r "
local function Msg(s)
    if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
        pcall(function()
            DEFAULT_CHAT_FRAME:AddMessage(PREFIX .. tostring(s))
        end)
    end
end

-- ---------------------------------------------------------------------------
-- Suppression table -- canonical form is lowercased, no color codes,
-- no trailing period, trimmed.
-- ---------------------------------------------------------------------------

local SUPPRESS_EXACT = {
    ["1v1 arena match just ended"] = true,
    ["2v2 arena match just ended"] = true,
}

-- ---------------------------------------------------------------------------
-- Normalize incoming text to canonical form for SUPPRESS_EXACT lookup.
-- ---------------------------------------------------------------------------

local function NormalizeForSuppress(msg)
    if type(msg) ~= "string" or msg == "" then return nil end
    -- strip |cffXXXXXX color start + |r color end
    local s = msg:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    -- trim leading / trailing whitespace
    s = s:gsub("^%s+", ""):gsub("%s+$", "")
    -- drop a single trailing period if present
    s = s:gsub("%.$", "")
    return s:lower()
end

local function ShouldSuppress(msg)
    local norm = NormalizeForSuppress(msg)
    if not norm then return false end
    return SUPPRESS_EXACT[norm] == true
end

-- ---------------------------------------------------------------------------
-- Hook each chat frame's :AddMessage. Idempotent (won't double-hook a
-- frame).  Stores the original under frame.__kaa_addmsg_orig.
-- ---------------------------------------------------------------------------

local hooked = false
local hookedCount = 0
local suppressedCount = 0

local function HookChatFrameAddMessage()
    if hooked then return end
    hooked = true
    local n = NUM_CHAT_WINDOWS or 10
    for i = 1, n do
        local frame = _G["ChatFrame" .. i]
        if frame and frame.AddMessage and not frame.__kaa_addmsg_orig then
            local orig = frame.AddMessage
            frame.__kaa_addmsg_orig = orig
            frame.AddMessage = function(self, text, r, g, b, id)
                if ShouldSuppress(text) then
                    suppressedCount = suppressedCount + 1
                    return
                end
                return orig(self, text, r, g, b, id)
            end
            hookedCount = hookedCount + 1
        end
    end
end

-- ---------------------------------------------------------------------------
-- Slash command (optional diagnostic)
--   /kaa          - show status
--   /kaa list     - list suppressed strings
-- ---------------------------------------------------------------------------

SLASH_KAA1 = "/kaa"
SlashCmdList["KAA"] = function(input)
    input = (input or ""):lower():match("^%s*(%S*)") or ""
    if input == "" or input == "status" then
        Msg(("hooked %d chat frames, suppressed %d messages this session"):format(
            hookedCount, suppressedCount))
    elseif input == "list" then
        Msg("suppressing:")
        for s in pairs(SUPPRESS_EXACT) do Msg("  " .. s) end
    elseif input == "help" then
        Msg("/kaa            - show status")
        Msg("/kaa list       - list suppressed strings")
    else
        Msg("unknown: " .. input .. " (try /kaa help)")
    end
end

-- ---------------------------------------------------------------------------
-- Bootstrap
-- ---------------------------------------------------------------------------

local boot = CreateFrame("Frame")
boot:RegisterEvent("PLAYER_LOGIN")
boot:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_LOGIN" then
        pcall(HookChatFrameAddMessage)
        Msg("|cff55ddffKill Arena Announcements v1.0.0|r loaded — "
            .. "suppressing 1v1 / 2v2 arena spam. /kaa for status.")
        self:UnregisterEvent("PLAYER_LOGIN")
    end
end)
