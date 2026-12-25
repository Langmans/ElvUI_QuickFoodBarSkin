--@debug@
-- Tests that run in the game, through WoWUnit (an addon of its own: install it to run them). They
-- check what the busted specs' test client only assumes: ElvUI's handlers and colours, and what
-- QuickFoodBar's list is made of. The packager drops what is between the debug markers.
-- tests/ingame_spec.lua runs the same tests on the test client.

local NAME, ns = ... ---@type string, QuickFoodBarSkinNamespace
local Unit = WoWUnit
if not Unit then return end

local E = ElvUI[1]
local AreEqual, IsTrue = Unit.AreEqual, Unit.IsTrue
local Tests = Unit(NAME, "PLAYER_LOGIN")

function Tests:ElvUIHasTheHandlersAndColoursUsed()
    local S = E:GetModule("Skins") --[[@as table<string, function>]]
    for _, handler in ipairs({ "HandleButton", "HandleCheckBox", "HandleFrame", "HandleIcon", "HandleScrollBar" }) do
        AreEqual("function", type(S[handler]))
    end
    AreEqual("number", type(E.media.bordercolor.r))
    AreEqual("number", type(E.media.rgbvaluecolor.r))
end

-- The list is made while QuickFoodBar loads, with the tabs of the style in use.
function Tests:TheListsTabsAreKnown()
    local list = _G.QuickFoodBarList --[[@as Frame?]]
    if not list or QuickFoodBarDB.style == "hypermodern" then return end
    local tabs = 0
    for _, child in ipairs({ list:GetChildren() }) do
        ---@cast child Frame
        if ns.Skin.Kind(child) == ns.Skin.kinds.tab then tabs = tabs + 1 end
    end
    IsTrue(tabs > 0)
end

-- Blizzard's basic window gets ElvUI's backdrop, see-through or not as the option says.
function Tests:AWindowGetsABackdrop()
    local window = CreateFrame("Frame", nil, UIParent, "BasicFrameTemplateWithInset") --[[@as QuickFoodBarSkinWindow]]
    window:Hide()
    ns.Skin.Window(window)
    local _, _, _, alpha = window:GetBackdropColor()
    AreEqual(ns.db().opaque, alpha > 0.99)
end
--@end-debug@
