--@debug@
-- Screenshots for development: the first time each of QuickFoodBar's frames comes up painted (its list
-- once per style), a grey chat line says which, then one screenshot. The whole file is a --@debug@
-- block, so only a copy straight from the repository has it; off until switched on, English only.

local NAME, ns = ... ---@type string, QuickFoodBarSkinNamespace
local E, G = ElvUI[1], ElvUI[5]

local SHOT_DELAY = 0.3 -- seconds for the game to draw what changed before the screenshot
local SHOT_GAP = 2 -- seconds at least between two screenshots
local lastShot = -SHOT_GAP
-- The kinds noticed in the moment being looked at, for one screenshot together.
---@type string[]
local pending = {}

G[NAME] = { dev = { on = false, shots = {} } }

---@return QuickFoodBarSkinDev
local function Dev()
    return E.global[NAME].dev
end

---The screenshot itself. C_Timer.After takes only a Lua function, not the client's Screenshot.
local function TakeScreenshot()
    Screenshot()
end

---Notes a kind for this moment's screenshot, when switched on and not shot yet.
---@param kind string
local function Notice(kind)
    local dev = Dev()
    if not dev.on or dev.shots[kind] then return end
    pending[#pending + 1] = kind
end

---One screenshot for the kinds noticed, each said in chat first. Within SHOT_GAP of the last one
---there is none, and the kinds stay unmarked, so they are shot the next time.
local function Flush()
    if #pending == 0 then return end
    if GetTime() - lastShot < SHOT_GAP then
        wipe(pending)
        return
    end
    local shots = Dev().shots
    for _, kind in ipairs(pending) do
        shots[kind] = date("%Y-%m-%d %H:%M:%S")
        print("|cff888888[" .. NAME .. " dev] " .. kind .. "|r")
    end
    wipe(pending)
    lastShot = GetTime()
    C_Timer.After(SHOT_DELAY, TakeScreenshot)
end

---Shoots a frame of QuickFoodBar's each time it comes up; the list once per style.
---@param frame Frame
---@param styled boolean
local function Follow(frame, styled)
    local function OnShow()
        Notice(frame:GetName() .. (styled and ", " .. QuickFoodBarDB.style or ""))
        Flush()
    end
    frame:HookScript("OnShow", OnShow)
    if frame:IsShown() then OnShow() end
end

---@param list Frame
hooksecurefunc(ns.Skin, "List", function(list)
    Follow(list, true)
end)

---@param window Frame
hooksecurefunc(ns.Skin, "Window", function(window)
    Follow(window, false)
end)

---The switch and the forget button, a box on the options page.
---@return table
function ns.DevOptions()
    return {
        type = "group",
        inline = true,
        name = "Development",
        order = 100,
        args = {
            on = {
                type = "toggle",
                name = "Dev screenshots",
                desc = "A screenshot the first time each kind of moment from the in-game checks happens. Repository copies only.",
                order = 1,
                get = function()
                    return Dev().on
                end,
                ---@param _ table AceConfig's info
                ---@param value boolean
                set = function(_, value)
                    Dev().on = value
                end,
            },
            forget = {
                type = "execute",
                name = "Forget the screenshots taken",
                order = 2,
                func = function()
                    wipe(Dev().shots)
                end,
            },
        },
    }
end
--@end-debug@
