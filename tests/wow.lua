-- A simulated client for the plugin. ElvUI: E with its media and profile, SetTemplate, CreateBackdrop
-- and CreateShadow as Toolkit.lua has them, the Skins module's handlers (each marks the frame with its
-- name), LibElvUIPlugin, AceLocale and LibAceConfigHelper. Eltruism and WindTools: their shadow
-- settings and makers. QuickFoodBar 0.3.1: its list with the rows, tabs and panel of each style, and
-- its three windows, built as its own code builds them, empty of what they do.
-- NewClient() resets the globals, loads the .toc's files, then logs in.

---@class TestClientOptions
---@field name string? the folder name the plugin is loaded under, default ElvUI_QuickFoodBarSkin
---@field quickFoodBar boolean? QuickFoodBar is loaded, default on
---@field style string? QuickFoodBar's own setting: neutral (default), blizzlike or hypermodern
---@field dev boolean? a copy straight from the repository: `--@debug@` blocks run (Dev.lua)
---@field db table? the plugin's settings in the profile, over its defaults
---@field eltruism boolean? Eltruism (ElvUI_EltreumUI) is loaded, with its shadows on (true) or off
---@field windtools boolean? ElvUI_WindTools is loaded, with its skins on (true) or off
---@field slotGlow boolean? Blizzlike rows of the Action bar variant, which light the icon
---@field windtoolsShadow boolean? WindTools' own shadow option, default on

---A file's source as the client gets it: from a release, where the packager comments out every line
---between `--@debug@` and `--@end-debug@`, unless `dev`. The line count stays, so coverage still
---points at the right lines.
---@param file string
---@param dev boolean
---@return string
local function AsPackaged(file, dev)
    local handle = assert(io.open(file, "rb"))
    local source = handle:read("*a")
    handle:close()
    if dev or not source:find("--@debug@", 1, true) then return source end
    local lines, inDebug = {}, false
    for line in (source .. "\n"):gmatch("(.-)\r?\n") do
        if line:match("^%s*%-%-@end%-debug@") then
            inDebug = false
        elseif inDebug then
            line = "--" .. line
        elseif line:match("^%s*%-%-@debug@") then
            inDebug = true
        end
        lines[#lines + 1] = line
    end
    return table.concat(lines, "\n")
end

---@param t table
---@return table
local function copy(t)
    local c = {}
    for k, v in pairs(t) do
        c[k] = type(v) == "table" and copy(v) or v
    end
    return c
end

-- The global frames made so far, taken away again for every client.
local globals = {}

---@param opts TestClientOptions?
function NewClient(opts)
    opts = opts or {}
    local name = opts.name or "ElvUI_QuickFoodBarSkin"
    local client = { modules = {}, ns = {}, NAME = name, now = 100, timers = {}, printed = {}, screenshots = 0 }
    for global in pairs(globals) do
        _G[global] = nil
    end
    globals = {}

    function GetTime()
        return client.now
    end
    C_Timer = {
        After = function(seconds, run)
            client.timers[#client.timers + 1] = { at = client.now + seconds, run = run }
        end,
    }
    function Screenshot()
        client.screenshots = client.screenshots + 1
    end
    date = os.date
    function print(line)
        client.printed[#client.printed + 1] = line
    end
    function wipe(t)
        for k in pairs(t) do
            t[k] = nil
        end
        return t
    end

    function hooksecurefunc(object, method, hook)
        local original = object[method]
        object[method] = function(...)
            local results = { original(...) }
            hook(...)
            return unpack(results)
        end
    end

    ---A region: a texture with its file, colour, alpha and whether it shows, or a font string with
    ---its text and colour.
    ---@param kind string
    ---@param parent table
    ---@param layer string?
    ---@return table
    local function Region(kind, parent, layer)
        local r = { kind = kind, parent = parent, layer = layer or "ARTWORK", shown = true, alpha = 1 }
        function r:IsObjectType(objectType)
            return self.kind == objectType
        end
        function r:GetDrawLayer()
            return self.layer
        end
        function r:SetAlpha(a)
            self.alpha = a
        end
        function r:Show()
            self.shown = true
        end
        function r:Hide()
            self.shown = false
        end
        function r:IsShown()
            return self.shown
        end
        function r:SetShown(shown)
            self.shown = shown and true or false
        end
        function r:SetAllPoints() end
        function r:SetTexture(file)
            self.file, self.color = file, nil
        end
        function r:GetTexture()
            return self.file
        end
        function r:SetColorTexture(...)
            self.file, self.color = nil, { ... }
        end
        function r:SetGradient(...)
            self.gradient = { ... }
        end
        function r:SetVertexColor(...)
            self.vertex = { ... }
        end
        function r:SetBlendMode(mode)
            self.blend = mode
        end
        function r:SetText(text)
            self.text = text
        end
        function r:GetText()
            return self.text
        end
        function r:FontTemplate(_, size, style)
            self.elvFont = { size, style }
        end
        function r:SetTextColor(...)
            self.textColor = { ... }
        end
        return r
    end

    ---Backdrop.lua's mixin, which keeps its pieces as textures of the frame itself; one will do here.
    ---@param f table
    local function Backdrop(f)
        function f:SetBackdrop(info)
            self.backdropInfo = info
            self.Center = self.Center or self:CreateTexture(nil, "BACKGROUND")
        end
        function f:SetBackdropColor(r, g, b, a)
            self.backdropColor = { r, g, b, a or 1 }
        end
        function f:GetBackdropColor()
            if self.backdropColor then return unpack(self.backdropColor) end
        end
        function f:SetBackdropBorderColor(r, g, b, a)
            self.borderColor = { r, g, b, a or 1 }
        end
        function f:GetBackdropBorderColor()
            if self.borderColor then return unpack(self.borderColor) end
        end
    end

    ---A frame as the client makes one, with the backdrop API on every frame but the ones on a
    ---Blizzard template without it (CreateFrame takes it off), ElvUI's toolkit, and the scripts a
    ---test can fire.
    ---@param objectType string? default "Frame"
    ---@param parent table?
    ---@param frameName string? a global name, as CreateFrame's
    ---@return table
    local function Frame(objectType, parent, frameName)
        local f = { objectType = objectType or "Frame", children = {}, regions = {}, scripts = {}, shown = true }
        f.parent, f.enabled, f.alpha = parent, true, 1
        f.strata = parent and parent.strata or "MEDIUM"
        if parent then parent.children[#parent.children + 1] = f end
        if frameName then
            _G[frameName] = f
            globals[frameName] = true
        end
        function f:IsObjectType(kind)
            return self.objectType == kind or (kind == "Button" and self.objectType == "CheckButton")
        end
        function f:IsForbidden()
            return self.forbidden == true
        end
        function f:GetFrameStrata()
            return self.strata
        end
        function f:SetFrameStrata(strata)
            self.strata = strata
        end
        function f:GetChildren()
            return unpack(self.children)
        end
        function f:GetNumChildren()
            return #self.children
        end
        function f:GetRegions()
            return unpack(self.regions)
        end
        function f:CreateTexture(_, layer)
            local t = Region("Texture", self, layer)
            self.regions[#self.regions + 1] = t
            return t
        end
        function f:CreateFontString(_, layer)
            local fs = Region("FontString", self, layer)
            self.regions[#self.regions + 1] = fs
            return fs
        end
        function f:DisableDrawLayer(layer)
            self.disabledLayer = layer
        end
        function f:SetAlpha(alpha)
            self.alpha = alpha
        end
        function f:Show()
            local came = not self.shown
            self.shown = true
            if came and self.scripts.OnShow then self.scripts.OnShow(self) end
        end
        function f:IsShown()
            return self.shown
        end
        function f:GetName()
            return frameName
        end
        function f:HookScript(event, hook)
            assert(not self.scripts[event])
            self.scripts[event] = hook
        end
        function f:Hide()
            self.shown = false
        end
        function f:SetSize(width, height)
            self.width, self.height = width, height
        end
        function f:GetParent()
            return self.parent
        end
        function f:IsVisible()
            return self.shown and (self.parent == nil or self.parent:IsVisible())
        end
        function f:IsEnabled()
            return self.enabled
        end
        function f:LockHighlight() end
        function f:UnlockHighlight() end
        function f:SetHighlightTexture(file)
            self.highlight = self.highlight or self:CreateTexture(nil, "HIGHLIGHT")
            self.highlight:SetTexture(file)
        end
        function f:GetHighlightTexture()
            return self.highlight
        end
        function f:SetFontString(fs)
            self.fontString = fs
        end
        function f:GetFontString()
            return self.fontString
        end
        function f:SetText(text)
            self.fontString:SetText(text)
        end
        function f:GetText()
            return self.fontString:GetText()
        end
        function f:SetScript(script, fn)
            self.scripts[script] = fn
        end
        Backdrop(f)
        function f:SetTemplate(...)
            return client.E:SetTemplate(self, ...)
        end
        function f:CreateBackdrop(template)
            self.backdrop = Frame("Frame", self)
            self.backdrop:SetTemplate(template)
        end
        function f:CreateShadow(size)
            self.shadow = Frame("Frame", self)
            self.shadow:SetBackdrop({ edgeSize = size })
            self.shadow.length = size
        end
        if f.objectType == "StatusBar" then
            function f:SetStatusBarTexture(file)
                self.file, self.barColor = file, { 1, 1, 1, 1 }
            end
            function f:SetStatusBarColor(...)
                self.barColor = { ... }
            end
            function f:GetStatusBarColor()
                return unpack(self.barColor)
            end
        end
        return f
    end

    ---Takes the backdrop API off a frame whose template has none.
    ---@param f table
    local function noBackdrop(f)
        f.SetBackdrop, f.SetBackdropColor, f.SetBackdropBorderColor = nil, nil, nil
        f.GetBackdropColor, f.GetBackdropBorderColor = nil, nil
    end

    function CreateColor(...)
        return { ... }
    end
    QuickFoodBarDB = { style = opts.style or "neutral" }

    UIParent = Frame("Frame")
    function CreateFrame(objectType, frameName, parent, template)
        local f = Frame(objectType, parent, frameName)
        template = template or ""
        if template:find("UIPanelButtonTemplate") or template == "InputBoxTemplate" then
            f.Left, f.Middle, f.Right = f:CreateTexture(), f:CreateTexture(), f:CreateTexture()
            f:SetFontString(f:CreateFontString())
        elseif template:find("UIPanelCloseButton") then
            function f:NarrationGetName() end
        elseif template == "UIPanelScrollFrameTemplate" then
            f.ScrollBar = Frame("Slider", f)
            f.ScrollBar.ScrollUpButton = Frame("Button", f.ScrollBar)
        elseif template == "BasicFrameTemplateWithInset" then
            noBackdrop(f)
            f.Bg, f.TitleBg, f.InsetBg = f:CreateTexture(), f:CreateTexture(), f:CreateTexture()
            f.TitleText = f:CreateFontString()
            f.CloseButton = CreateFrame("Button", nil, f, "UIPanelCloseButton")
        end
        return f
    end

    -- C_AddOns: whether QuickFoodBar is loaded.
    C_AddOns = {
        IsAddOnLoaded = function(addon)
            return addon == "QuickFoodBar" and opts.quickFoodBar ~= false
        end,
    }

    -- LibStub with the libraries the plugin asks for.
    local locales = {}
    local ACH = {}
    function ACH:Group(groupName, desc, order, childGroups, get, set)
        return { type = "group", name = groupName, desc = desc, order = order, get = get, set = set, args = {} }
    end
    function ACH:Toggle(toggleName, desc, order, _, _, width, get, set, disabled)
        return {
            type = "toggle",
            name = toggleName,
            desc = desc,
            order = order,
            width = width,
            get = get,
            set = set,
            disabled = disabled,
        }
    end
    function ACH:Description(descName, order)
        return { type = "description", name = descName, order = order }
    end
    local libs = {
        ["AceLocale-3.0"] = {
            NewLocale = function(_, app, _, isDefault)
                if not isDefault then return nil end
                locales[app] = {}
                return locales[app]
            end,
            GetLocale = function(_, app)
                return locales[app]
            end,
        },
        ["LibElvUIPlugin-1.0"] = {
            RegisterPlugin = function(_, pluginName, callback)
                client.plugin = pluginName
                client.optionsCallback = callback
            end,
        },
    }
    -- ElvUI's LibStub: a call gets a library, NewLibrary registers one (the embedded LibElvLook).
    LibStub = setmetatable({
        NewLibrary = function(_, major)
            libs[major] = {}
            return libs[major]
        end,
    }, {
        __call = function(_, libName)
            return assert(libs[libName], "no library " .. libName)
        end,
    })

    -- ElvUI: the engine, its profile defaults (P) and media.
    local E = { Libs = { ACH = ACH }, Options = { args = {} }, private = {} }
    local P = {}
    E.media = {
        backdropcolor = { r = 0.1, g = 0.1, b = 0.1 },
        backdropfadecolor = { r = 0.06, g = 0.06, b = 0.06, a = 0.8 },
        bordercolor = { r = 0, g = 0, b = 0 },
        rgbvaluecolor = { r = 0.2, g = 0.6, b = 1 },
        blankTex = "Interface\\ElvUI\\Blank",
        normTex = "Interface\\ElvUI\\Norm",
    }
    client.E = E

    ---Toolkit.lua's SetTemplate: the backdrop API on a frame without it, ElvUI's blank backdrop, its
    ---colours (the faded one for "Transparent"), the border colour.
    function E:SetTemplate(frame, template, _, ignoreUpdates)
        if not frame.SetBackdrop then Backdrop(frame) end
        frame.template, frame.ignoreUpdates = template or "Default", ignoreUpdates
        frame.templated = (frame.templated or 0) + 1
        frame:SetBackdrop({ edgeFile = self.media.blankTex, bgFile = self.media.blankTex, edgeSize = 1 })
        local c = template == "Transparent" and self.media.backdropfadecolor or self.media.backdropcolor
        frame:SetBackdropColor(c.r, c.g, c.b, template == "Transparent" and frame.customBackdropAlpha or c.a or 1)
        local b = self.media.bordercolor
        frame:SetBackdropBorderColor(b.r, b.g, b.b, 1)
    end
    function E:UpdateMedia(_) end

    -- Skins.lua's handlers: each adds its name to the frame's list.
    local S = {}
    for _, handler in ipairs({
        "HandleButton",
        "HandleCloseButton",
        "HandleCheckBox",
        "HandleFrame",
        "HandleIcon",
        "HandleScrollBar",
    }) do
        S[handler] = function(_, frame)
            frame.handled = (frame.handled and frame.handled .. " " or "") .. handler
            if handler == "HandleFrame" then frame:SetTemplate("Transparent") end
        end
    end
    function E:GetModule(moduleName)
        return ({ Skins = S })[moduleName]
    end
    function E:NewModule(moduleName)
        local module = { name = moduleName }
        function module:GetName()
            return self.name
        end
        function module:SecureHook(object, method, handler)
            hooksecurefunc(object, method, function(...)
                self[handler](self, ...)
            end)
        end
        client.modules[moduleName] = module
        return module
    end
    function E:RegisterModule(moduleName)
        client.registered = moduleName
    end
    local G = {}
    ElvUI = { E, {}, {}, P, G }

    -- QuickFoodBar's gold, and its two border colours for a tab.
    local GOLD, EDGE_ON, EDGE_OFF = { 1, 0.82, 0 }, { 0.79, 0.64, 0.15 }, { 0.29, 0.23, 0.12 }

    ---Chrome.Border: four edge textures.
    ---@param f table
    ---@return table[]
    local function Edges(f)
        local edges = {}
        for i = 1, 4 do
            edges[i] = f:CreateTexture(nil, "BORDER")
        end
        return edges
    end

    -- A row, a tab and the panel, as each style in ui/skins/ makes them.
    local styles = {}

    ---@param parent table
    ---@return table row
    function styles.neutral(parent)
        local row = CreateFrame("Button", nil, parent, "SecureActionButtonTemplate")
        row.Bg, row.Glow = row:CreateTexture(nil, "BACKGROUND"), row:CreateTexture(nil, "BORDER")
        row.Accent, row.IconEdge, row.Icon = row:CreateTexture(), row:CreateTexture(), row:CreateTexture()
        row.KeyCap = CreateFrame("Frame", nil, row)
        row.KeyCap.Rim = { row.KeyCap:CreateTexture(), row.KeyCap:CreateTexture() }
        row.Key = row.KeyCap:CreateFontString()
        function row:SetSelected(selected)
            self.Glow:SetShown(selected)
            self.Accent:SetShown(selected)
            self.Key:SetTextColor(unpack(selected and GOLD or { 0.8, 0.8, 0.78 }))
        end
        row:SetSelected(false)
        return row
    end

    ---@param parent table
    ---@return table row
    function styles.blizzlike(parent)
        local row = CreateFrame("Button", nil, parent, "SecureActionButtonTemplate")
        row.Glow = row:CreateTexture(nil, "BORDER")
        row.Glow:SetTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
        row.Glow:SetBlendMode("ADD")
        row.Glow:SetAlpha(0.75)
        row.Divider, row.Icon, row.Slot = row:CreateTexture(), row:CreateTexture(), row:CreateTexture()
        if opts.slotGlow then row.SlotGlow = row:CreateTexture() end
        row.Key = row:CreateFontString()
        function row:SetSelected(selected)
            self.Glow:SetShown(selected)
        end
        row:SetSelected(false)
        return row
    end

    ---@param parent table
    ---@return table row
    function styles.hypermodern(parent)
        local row = CreateFrame("Button", nil, parent, "SecureActionButtonTemplate")
        row.Bg, row.Lit, row.Accent = { row:CreateTexture() }, { row:CreateTexture() }, { row:CreateTexture() }
        row.Glow, row.Icon, row.Key = row:CreateTexture(), row:CreateTexture(), row:CreateFontString()
        function row:SetSelected() end
        return row
    end

    ---Chrome.BoxTab, or Hypermodern's segment.
    ---@param parent table
    ---@param style string
    ---@return table
    local function Tab(parent, style)
        local b = CreateFrame("Button", nil, parent)
        b.Bg = b:CreateTexture(nil, "BACKGROUND")
        b.Label = b:CreateFontString()
        if style == "hypermodern" then return b end
        b.Edges = Edges(b)
        function b:ShowState()
            for _, t in ipairs(self.Edges) do
                t:SetColorTexture(unpack(self.active and EDGE_ON or EDGE_OFF))
            end
        end
        function b:Set(active)
            self.active = active
            self:ShowState(false)
        end
        return b
    end

    ---Blizzlike's panel with a border, and in one variant a banner.
    ---@param parent table
    ---@return table
    local function Panel(parent)
        local panel = CreateFrame("Frame", nil, parent, "BackdropTemplate")
        panel:SetBackdrop({ edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border" })
        Edges(panel)
        panel.Title = panel:CreateFontString()
        function panel:SetTitle() end
        return panel
    end

    ---ListView.New: the list, hidden and without rows, with the hidden buttons for clicks and the wheel,
    ---the gear and the tabs of the style. Layout(count) lays rows out as opening it does.
    ---@param frameName string? default QuickFoodBarList
    ---@return table frame
    function client:List(frameName)
        local style = QuickFoodBarDB.style
        local f = CreateFrame("Frame", frameName or "QuickFoodBarList", UIParent)
        f:Hide()
        f.pick = CreateFrame("Button", nil, f, "SecureActionButtonTemplate")
        f.gear = CreateFrame("Button", nil, f)
        f.gear.Icon = f.gear:CreateTexture()
        f.rows, f.tabs = {}, { Tab(f, style), Tab(f, style) }
        f.panel = style == "blizzlike" and Panel(f) or nil
        function f:Layout(count)
            for i = #self.rows + 1, count do
                self.rows[i] = styles[style](self)
            end
            for i, tab in ipairs(self.tabs) do
                if tab.Set then tab:Set(i == 1) end
            end
            self:SetSize(250, 40 * count)
        end
        return f
    end

    ---The frame all three windows start from.
    ---@param frameName string
    ---@return table
    local function Window(frameName)
        return CreateFrame("Frame", frameName, UIParent, "BasicFrameTemplateWithInset")
    end

    ---WelcomeBox.lua's window; the button of the style in use is lit before anybody sees it.
    ---@return table
    function client:Welcome()
        local f = Window("QuickFoodBarWelcome")
        local function Button()
            return CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
        end
        f.SetKey, f.ActionBar, f.Okay, f.Styles = Button(), Button(), Button(), {}
        for i, value in ipairs({ "blizzlike", "neutral", "hypermodern" }) do
            f.Styles[i] = Button()
            f.Styles[i].value = value
        end
        f.DontShow = CreateFrame("CheckButton", nil, f, "UICheckButtonTemplate")
        return f
    end

    ---HelpBox.lua's window.
    ---@return table
    function client:Help()
        return Window("QuickFoodBarHelp")
    end

    ---ExportBox.lua's window.
    ---@return table
    function client:Export()
        local f = Window("QuickFoodBarExport")
        f.Edit = CreateFrame("EditBox", nil, CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate"))
        return f
    end

    -- The list is made while QuickFoodBar loads, which is before ElvUI's plugins start.
    client.list = opts.quickFoodBar ~= false and client:List() or nil

    -- The plugin's files, then login: ElvUI reads the profile, defaults included.
    for _, file in ipairs(TOC_FILES) do
        assert(loadstring(AsPackaged(file, opts.dev), "@" .. file))(name, client.ns)
    end
    E.db, E.global = copy(P), copy(G)
    for k, v in pairs(opts.db or {}) do
        E.db[name][k] = v
    end
    -- WindTools: its skin settings and its Skins module's CreateShadow.
    _G.WindTools = nil
    if opts.windtools ~= nil then
        E.private.WT = { skins = { enable = opts.windtools, shadow = opts.windtoolsShadow ~= false } }
        local W = {
            Modules = {
                Skins = {
                    CreateShadow = function(_, frame)
                        frame.shadow = Frame("Frame", frame)
                        frame.shadow.wind = true
                    end,
                },
            },
        }
        _G.WindTools = { W }
    end
    -- Eltruism: its shadow settings and ShadowColor.
    _G.ElvUI_EltreumUI = nil
    if opts.eltruism ~= nil then
        E.db.ElvUI_EltreumUI = { skins = { shadow = { enable = opts.eltruism, length = 4 } } }
        _G.ElvUI_EltreumUI = {
            ShadowColor = function(_, shadow)
                shadow.colored = true
            end,
        }
    end
    for _, module in pairs(client.modules) do
        module:Initialize()
    end

    ---Lets the clock run, and the timers with it.
    ---@param seconds number
    function client:Advance(seconds)
        self.now = self.now + seconds
        local due = self.timers
        self.timers = {}
        for _, timer in ipairs(due) do
            if timer.at <= self.now then
                timer.run()
            else
                self.timers[#self.timers + 1] = timer
            end
        end
    end
    ---Lets time pass: the OnUpdate of every frame on UIParent that shows.
    ---@param elapsed number? default 1 second
    function client:Tick(elapsed)
        for _, frame in ipairs({ UIParent:GetChildren() }) do
            local update = frame.scripts.OnUpdate
            if update and frame:IsVisible() then update(frame, elapsed or 1) end
        end
    end
    ---Loads ElvUI_Options: LibElvUIPlugin runs the plugin's callback.
    function client:LoadOptions()
        self.optionsCallback()
        return E.Options.args[name]
    end
    ---Changes a setting as its option on the page does.
    function client:Set(key, value)
        local page = self:LoadOptions();
        (page.args[key].set or page.set)({ key }, value)
    end
    return client
end
