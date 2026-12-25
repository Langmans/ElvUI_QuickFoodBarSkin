-- The painters. A part of the list is known by the fields QuickFoodBar gives it (Skin.Kind), and is
-- painted once. ElvUI recolours its own backdrops when its colours change; what else has its value
-- colour, or follows a setting, is in the tables below and painted again by Refresh.

local _, ns = ... ---@type string, QuickFoodBarSkinNamespace
local E = ElvUI[1]
local S = E:GetModule("Skins") ---@type ElvUISkins
local look = LibStub("LibElvLook-1.0") ---@type LibElvLook

local Skin = {}
ns.Skin = Skin

-- The parts of the list the skin knows. Hypermodern's rows and tabs are none of these.
Skin.kinds = {
    neutralRow = "neutralRow",
    panel = "panel",
    slotRow = "slotRow",
    tab = "tab",
}
local kinds = Skin.kinds

local GLOW_ALPHA = 0.3 -- of a lit row, icon or button
local KEY_SIZE = 11 -- QuickFoodBar's own, which fits its key cap
local KEY_TEXT = { r = 0.8, g = 0.8, b = 0.78 } -- the key's number on a row that is not lit

-- The backdrops, each with whether a shadow goes round it.
local backdrops = setmetatable({}, { __mode = "k" }) ---@type table<Frame, boolean>
-- What is all in the value colour, and how see-through.
local lit = setmetatable({}, { __mode = "k" }) ---@type table<Texture, number>
-- The glows of Neutral rows, which fade out to the right.
local glows = setmetatable({}, { __mode = "k" }) ---@type table<Texture, boolean>
-- The icons' edges, in the border colour.
local edges = setmetatable({}, { __mode = "k" }) ---@type table<Texture, boolean>
-- The frames whose border tells whether they are lit, with how to paint that.
local states = setmetatable({}, { __mode = "k" }) ---@type table<Frame, fun(frame: Frame)>

---Makes a frame's own textures invisible, before ElvUI's backdrop comes on.
---@param frame Frame
local function hideTextures(frame)
    for _, region in ipairs({ frame:GetRegions() }) do
        if region:IsObjectType("Texture") then region:SetAlpha(0) end
    end
end

---ElvUI's see-through backdrop, or without the see-through.
---@param frame Frame
local function paintBackdrop(frame)
    frame.customBackdropAlpha = ns.db().opaque and 1 or nil
    frame:SetTemplate("Transparent")
    if backdrops[frame] then look:SetShadow(frame, ns.db().shadow) end
end

---@param frame Frame
---@param shadow boolean
local function addBackdrop(frame, shadow)
    backdrops[frame] = shadow
    paintBackdrop(frame)
end

---@param texture Texture
local function paintLit(texture)
    local c = E.media.rgbvaluecolor
    texture:SetColorTexture(c.r, c.g, c.b, lit[texture])
end

---@param texture Texture
---@param alpha number
local function addLit(texture, alpha)
    lit[texture] = alpha
    paintLit(texture)
end

---@param glow Texture
local function paintGlow(glow)
    local c = E.media.rgbvaluecolor
    glow:SetGradient("HORIZONTAL", CreateColor(c.r, c.g, c.b, GLOW_ALPHA), CreateColor(c.r, c.g, c.b, 0))
end

---@param edge Texture
local function paintEdge(edge)
    local c = E.media.bordercolor
    edge:SetColorTexture(c.r, c.g, c.b, 1)
end

---@param frame Frame
---@param on boolean?
local function paintBorder(frame, on)
    local c = on and E.media.rgbvaluecolor or E.media.bordercolor
    frame:SetBackdropBorderColor(c.r, c.g, c.b, 1)
end

---The key cap of a Neutral row, lit along with the row.
---@param frame Frame
---@param selected boolean? default: as the row is now
local function paintKey(frame, selected)
    local row = frame --[[@as QuickFoodBarNeutralRow]]
    if selected == nil then selected = row.Accent:IsShown() end
    paintBorder(row.KeyCap, selected)
    local c = selected and E.media.rgbvaluecolor or KEY_TEXT
    row.Key:SetTextColor(c.r, c.g, c.b)
end

---A tab, lit while it is the one in use or under the mouse.
---@param frame Frame
---@param hover boolean?
local function paintTab(frame, hover)
    paintBorder(frame, (frame --[[@as QuickFoodBarTab]]).active or hover)
end

-- How each kind is painted the first time.
local painters = {
    ---@param frame Frame
    [kinds.neutralRow] = function(frame)
        local row = frame --[[@as QuickFoodBarNeutralRow]]
        row.Bg:SetAlpha(0)
        addBackdrop(row, false)
        glows[row.Glow], edges[row.IconEdge] = true, true
        paintGlow(row.Glow)
        paintEdge(row.IconEdge)
        addLit(row.Accent, 1)
        hideTextures(row.KeyCap)
        row.KeyCap:SetTemplate("Default")
        row.Key:FontTemplate(nil, KEY_SIZE, "OUTLINE")
        states[row] = paintKey
        paintKey(row)
        hooksecurefunc(row, "SetSelected", paintKey)
    end,
    ---@param frame Frame
    [kinds.slotRow] = function(frame)
        local row = frame --[[@as QuickFoodBarSlotRow]]
        row.Slot:SetAlpha(0)
        S:HandleIcon(row.Icon, true)
        row.Glow:SetBlendMode("BLEND")
        row.Glow:SetAlpha(1)
        addLit(row.Glow, GLOW_ALPHA)
        if row.SlotGlow then
            row.SlotGlow:SetBlendMode("BLEND")
            addLit(row.SlotGlow, GLOW_ALPHA)
        end
    end,
    ---@param frame Frame
    [kinds.tab] = function(frame)
        hideTextures(frame)
        addBackdrop(frame, false)
        states[frame] = paintTab
        paintTab(frame)
        hooksecurefunc(frame, "ShowState", paintTab)
    end,
    -- The panel's own border is a backdrop: ElvUI's goes on a frame behind it.
    ---@param frame Frame
    [kinds.panel] = function(frame)
        hideTextures(frame)
        frame:CreateBackdrop("Transparent")
        addBackdrop(frame.backdrop --[[@as Frame]], true)
    end,
} ---@type table<string, fun(frame: Frame)>

---What part of the list a frame is.
---@param frame Frame
---@return string? kind one of Skin.kinds
function Skin.Kind(frame)
    local part = frame --[[@as QuickFoodBarPart]]
    if part.KeyCap and part.Key and part.Bg and part.Glow and part.Accent and part.IconEdge then
        return kinds.neutralRow
    end
    if part.Slot and part.Icon and part.Glow then return kinds.slotRow end
    if part.Edges and part.ShowState then return kinds.tab end
    if part.SetTitle and part.Title then return kinds.panel end
    return nil
end

---The list, or a preview of it: its parts now, and those it gets later. QuickFoodBar sets the list's
---size each time it has laid the rows out, before they are on the screen.
---@param list Frame
function Skin.List(list)
    local count = 0
    local seen = setmetatable({}, { __mode = "k" }) ---@type table<Frame, boolean>
    local function visit()
        if list:GetNumChildren() == count then return end
        count = list:GetNumChildren()
        for _, child in ipairs({ list:GetChildren() }) do
            ---@cast child Frame
            local kind = not seen[child] and Skin.Kind(child)
            seen[child] = true
            if kind then painters[kind](child) end
        end
    end
    visit()
    hooksecurefunc(list, "SetSize", visit)
end

---A window on Blizzard's basic frame.
---@param frame Frame
function Skin.Window(frame)
    S:HandleFrame(frame)
    addBackdrop(frame, true)
end

---The window with text to copy.
---@param frame Frame
function Skin.Export(frame)
    Skin.Window(frame)
    local scroll = (frame --[[@as QuickFoodBarExport]]).Edit:GetParent() --[[@as QuickFoodBarScroll]]
    S:HandleScrollBar(scroll.ScrollBar)
end

---A button QuickFoodBar lights by locking its highlight, which ElvUI's look has none of.
---@param button Button
---@param on boolean lit now
local function skinChoice(button, on)
    S:HandleButton(button)
    local mark = button:CreateTexture(nil, "BORDER")
    mark:SetAllPoints()
    addLit(mark, GLOW_ALPHA)
    mark:SetShown(on)
    hooksecurefunc(button, "LockHighlight", function()
        mark:Show()
    end)
    hooksecurefunc(button, "UnlockHighlight", function()
        mark:Hide()
    end)
end

---The first-use window. The button of the style in use was lit before the window was found.
---@param frame Frame
function Skin.Welcome(frame)
    local welcome = frame --[[@as QuickFoodBarWelcome]]
    Skin.Window(frame)
    S:HandleButton(welcome.SetKey)
    S:HandleButton(welcome.ActionBar)
    S:HandleButton(welcome.Okay)
    S:HandleCheckBox(welcome.DontShow)
    for _, button in ipairs(welcome.Styles) do
        skinChoice(button, button.value == QuickFoodBarDB.style)
    end
end

---Paints everything again that follows ElvUI's media or a setting.
function Skin.Refresh()
    for frame in pairs(backdrops) do
        paintBackdrop(frame)
    end
    for texture in pairs(lit) do
        paintLit(texture)
    end
    for glow in pairs(glows) do
        paintGlow(glow)
    end
    for edge in pairs(edges) do
        paintEdge(edge)
    end
    for frame, paint in pairs(states) do
        paint(frame)
    end
end
