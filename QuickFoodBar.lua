-- Where QuickFoodBar's frames are. Its list is there from the start. Its windows and the list's
-- previews are made on first use, which it tells nobody, so a few times a second this looks whether
-- one has come, until all have.

local _, ns = ... ---@type string, QuickFoodBarSkinNamespace
local Skin = ns.Skin

local QuickFoodBar = {}
ns.QuickFoodBar = QuickFoodBar

local INTERVAL = 0.1 -- seconds between two looks

-- The frames made later, by global name, each with its painter.
local LATER = {
    QuickFoodBarExport = Skin.Export,
    QuickFoodBarHelp = Skin.Window,
    QuickFoodBarPreviewList = Skin.List, -- in Edit Mode
    QuickFoodBarWelcome = Skin.Welcome,
    QuickFoodBarWelcomePreviewList = Skin.List,
}

---@param name string
---@param paint fun(frame: Frame)
---@return boolean found
local function try(name, paint)
    local frame = _G[name] --[[@as Frame?]]
    if not frame then return false end
    ns.Log("found", name)
    paint(frame)
    return true
end

---Paints the list, and starts looking for the rest.
function QuickFoodBar.Start()
    try("QuickFoodBarList", Skin.List)
    local wait = 0
    ---@param frame Frame
    ---@param elapsed number
    local function onUpdate(frame, elapsed)
        wait = wait + elapsed
        if wait < INTERVAL then return end
        wait = 0
        for name, paint in pairs(LATER) do
            if try(name, paint) then LATER[name] = nil end
        end
        if not next(LATER) then frame:SetScript("OnUpdate", nil) end
    end
    CreateFrame("Frame", nil, UIParent):SetScript("OnUpdate", onUpdate)
end
