-- The plugin's ElvUI module. Its settings live in ElvUI's profile under the folder name
-- (E.db[NAME]). At login, with QuickFoodBar loaded, QuickFoodBar.lua hands its frames to Skin.lua.

local NAME, ns = ... ---@type string, QuickFoodBarSkinNamespace
local E, P = ElvUI[1], ElvUI[4]

ns.NAME = NAME

P[NAME] = {
    opaque = false,
    shadow = true,
}

local M = E:NewModule(NAME, "AceHook-3.0")

---The plugin's settings in the current profile.
---@return QuickFoodBarSkinSettings
function ns.db()
    return E.db[NAME] --[[@as QuickFoodBarSkinSettings]]
end

---Paints everything skinned again with the current settings and ElvUI's media.
function ns.Update()
    if ns.loaded then ns.Skin.Refresh() end
end

---After ElvUI read its media again. With a media type it is SharedMedia announcing a new font or
---texture, which changes nothing of ElvUI's own.
---@param _ table E
---@param mediaType string?
function M:MediaChanged(_, mediaType)
    if not mediaType then ns.Update() end
end

function M:Initialize()
    LibStub("LibElvUIPlugin-1.0"):RegisterPlugin(NAME, ns.InsertOptions)
    self:SecureHook(E, "UpdateMedia", "MediaChanged")
    if not C_AddOns.IsAddOnLoaded("QuickFoodBar") then
        ns.Log("start", "QuickFoodBar", "not loaded")
        return
    end
    ns.Log("start", "QuickFoodBar found")
    ns.loaded = true
    ns.QuickFoodBar.Start()
end

E:RegisterModule(M:GetName())
