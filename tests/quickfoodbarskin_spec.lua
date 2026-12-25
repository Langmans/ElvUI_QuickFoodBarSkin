-- The plugin on the test client (tests/wow.lua): QuickFoodBar's list in its Neutral and Blizzlike
-- styles, its windows however late they are made, the shadows and the options page.

---@param c table an ElvUI colour
---@param a number?
---@return number[]
local function rgba(c, a)
    return { c.r, c.g, c.b, a or 1 }
end

---A client whose list has been opened with rows in it.
---@param opts TestClientOptions?
---@return table client, table list
local function withRows(opts)
    local client = NewClient(opts)
    client.list:Layout(2)
    return client, client.list
end

describe("the plugin", function()
    it("takes every name the game sees from its folder", function()
        local client = NewClient({ name = "Tester" })
        assert.are.equal("Tester", client.plugin)
        assert.are.equal("Tester", client.registered)
        assert.is_table(client.E.db.Tester)
        assert.is_table(client:LoadOptions())
    end)

    it("does nothing without QuickFoodBar", function()
        local client = NewClient({ quickFoodBar = false })
        local help = client:Help()
        client:Tick()
        client.E:UpdateMedia()
        assert.is_nil(help.handled)
    end)
end)

describe("the list in the Neutral style", function()
    it("has every row on ElvUI's backdrop, also those made later", function()
        local _, list = withRows()
        assert.are.equal("Transparent", list.rows[1].template)
        assert.are.equal(0, list.rows[1].Bg.alpha)
        list:Layout(4)
        assert.are.equal("Transparent", list.rows[4].template)
        assert.are.equal(1, list.rows[1].templated)
    end)

    it("lights the row under the mouse in ElvUI's value colour", function()
        local client, list = withRows()
        local row, value = list.rows[1], client.E.media.rgbvaluecolor
        assert.are.same(rgba(value), row.Accent.color)
        local from, to = row.Glow.gradient[2], row.Glow.gradient[3]
        assert.are.same(rgba(value, 0.3), from)
        assert.are.same(rgba(value, 0), to)
    end)

    it("has the key on a flat cap, its border and number in the value colour while the row is lit", function()
        local client, list = withRows()
        local row, media = list.rows[1], client.E.media
        assert.are.equal("Default", row.KeyCap.template)
        assert.are.equal(0, row.KeyCap.Rim[1].alpha)
        assert.are.same({ 11, "OUTLINE" }, row.Key.elvFont)
        row:SetSelected(true)
        assert.are.same(rgba(media.rgbvaluecolor), row.KeyCap.borderColor)
        assert.are.same({ 0.2, 0.6, 1 }, row.Key.textColor)
        row:SetSelected(false)
        assert.are.same(rgba(media.bordercolor), row.KeyCap.borderColor)
        assert.are.same({ 0.8, 0.8, 0.78 }, row.Key.textColor)
    end)

    it("has the icon's edge in ElvUI's border colour", function()
        local client, list = withRows()
        assert.are.same(rgba(client.E.media.bordercolor), list.rows[1].IconEdge.color)
    end)

    it("has flat tabs, the one in use and the one under the mouse with a lit border", function()
        local client, list = withRows()
        local media = client.E.media
        local on, off = list.tabs[1], list.tabs[2]
        assert.are.equal("Transparent", on.template)
        assert.are.equal(0, on.Bg.alpha)
        assert.are.equal(0, on.Edges[1].alpha)
        assert.are.same(rgba(media.rgbvaluecolor), on.borderColor)
        assert.are.same(rgba(media.bordercolor), off.borderColor)
        off:ShowState(true)
        assert.are.same(rgba(media.rgbvaluecolor), off.borderColor)
        off:ShowState(false)
        assert.are.same(rgba(media.bordercolor), off.borderColor)
    end)

    it("leaves the gear and the hidden buttons alone", function()
        local _, list = withRows()
        assert.is_nil(list.gear.template)
        assert.is_nil(list.pick.template)
    end)
end)

describe("the list in the Blizzlike style", function()
    it("has its panel on ElvUI's backdrop, without Blizzard's art", function()
        local _, list = withRows({ style = "blizzlike" })
        assert.are.equal("Transparent", list.panel.backdrop.template)
        for _, region in ipairs(list.panel.regions) do
            if region.kind == "Texture" then assert.are.equal(0, region.alpha) end
        end
        assert.are.equal(1, list.panel.Title.alpha)
    end)

    it("has ElvUI's border on the icons and a flat glow", function()
        local client, list = withRows({ style = "blizzlike" })
        local row = list.rows[1]
        assert.are.equal("HandleIcon", row.Icon.handled)
        assert.are.equal(0, row.Slot.alpha)
        assert.are.same(rgba(client.E.media.rgbvaluecolor, 0.3), row.Glow.color)
        assert.are.equal("BLEND", row.Glow.blend)
        assert.are.equal(1, row.Glow.alpha)
        assert.is_nil(row.template)
    end)

    it("lights the icon where the variant does", function()
        local client, list = withRows({ style = "blizzlike", slotGlow = true })
        assert.are.same(rgba(client.E.media.rgbvaluecolor, 0.3), list.rows[1].SlotGlow.color)
    end)
end)

describe("the list in the Hypermodern style", function()
    it("stays as it is", function()
        local _, list = withRows({ style = "hypermodern" })
        assert.is_nil(list.rows[1].template)
        assert.is_nil(list.tabs[1].template)
        assert.are.equal(1, list.rows[1].Bg[1].alpha)
    end)
end)

describe("the previews of the list", function()
    it("are painted once they are made, with the rows they have then and get later", function()
        local client = NewClient()
        for _, name in ipairs({ "QuickFoodBarPreviewList", "QuickFoodBarWelcomePreviewList" }) do
            local preview = client:List(name)
            preview:Layout(1)
            client:Tick()
            assert.are.equal("Transparent", preview.rows[1].template)
            preview:Layout(2)
            assert.are.equal("Transparent", preview.rows[2].template)
        end
    end)
end)

describe("the windows", function()
    it("are looked for only now and then, and painted once", function()
        local client = NewClient()
        local help = client:Help()
        client:Tick(0.01)
        assert.is_nil(help.handled)
        client:Tick()
        client:Tick()
        assert.are.equal("HandleFrame", help.handled)
    end)

    it("have the export's scroll bar in ElvUI's look", function()
        local client = NewClient()
        local export = client:Export()
        client:Tick()
        assert.are.equal("HandleScrollBar", export.Edit:GetParent().ScrollBar.handled)
    end)

    it("have the first-use window's buttons and tick box in ElvUI's look", function()
        local client = NewClient()
        local welcome = client:Welcome()
        client:Tick()
        for _, button in ipairs({ welcome.SetKey, welcome.ActionBar, welcome.Okay, welcome.Styles[3] }) do
            assert.are.equal("HandleButton", button.handled)
        end
        assert.are.equal("HandleCheckBox", welcome.DontShow.handled)
    end)

    it("light the button of the style in use, now and after another is picked", function()
        local client = NewClient({ style = "blizzlike" })
        local welcome = client:Welcome()
        client:Tick()
        local blizzlike, neutral = welcome.Styles[1], welcome.Styles[2]
        local mark = blizzlike.regions[#blizzlike.regions]
        local other = neutral.regions[#neutral.regions]
        assert.are.same(rgba(client.E.media.rgbvaluecolor, 0.3), mark.color)
        assert.is_true(mark.shown)
        assert.is_false(other.shown)
        blizzlike:UnlockHighlight()
        neutral:LockHighlight()
        assert.is_false(mark.shown)
        assert.is_true(other.shown)
    end)

    it("are no longer looked for when all are there", function()
        local client = NewClient()
        client:Help()
        client:Export()
        client:Welcome()
        client:List("QuickFoodBarPreviewList")
        client:List("QuickFoodBarWelcomePreviewList")
        client:Tick()
        for _, frame in ipairs({ UIParent:GetChildren() }) do
            assert.is_nil(frame.scripts.OnUpdate)
        end
    end)
end)

describe("a change of ElvUI's colours", function()
    it("reaches what is painted, the lit parts included", function()
        local client, list = withRows()
        local row = list.rows[1]
        row:SetSelected(true)
        client.E.media.rgbvaluecolor = { r = 1, g = 0, b = 0 }
        client.E:UpdateMedia("font")
        assert.are.same({ 0.2, 0.6, 1, 1 }, row.Accent.color)
        client.E:UpdateMedia()
        assert.are.same({ 1, 0, 0, 1 }, row.Accent.color)
        assert.are.same({ 1, 0, 0, 1 }, row.KeyCap.borderColor)
        assert.are.same({ 1, 0, 0, 1 }, list.tabs[1].borderColor)
    end)
end)

describe("the opaque switch", function()
    it("takes the see-through out of the rows, the tabs, the panel and the windows", function()
        local client, list = withRows()
        local help = client:Help()
        client:Tick()
        assert.are.equal(0.8, list.rows[1].backdropColor[4])
        client:Set("opaque", true)
        for _, frame in ipairs({ list.rows[1], list.tabs[1], help }) do
            assert.are.equal(1, frame.backdropColor[4])
        end
        client:Set("opaque", false)
        assert.are.equal(0.8, help.backdropColor[4])
    end)
end)

describe("the shadows", function()
    it("go round the panel and the windows, and follow the switch", function()
        local client, list = withRows({ style = "blizzlike", eltruism = true })
        local help = client:Help()
        client:Tick()
        for _, frame in ipairs({ list.panel.backdrop, help }) do
            assert.is_true(frame.shadow.shown)
        end
        client:Set("shadow", false)
        assert.is_false(help.shadow.shown)
        client:Set("shadow", true)
        assert.is_true(help.shadow.shown)
    end)

    it("are not round every single row", function()
        local _, list = withRows({ eltruism = true })
        assert.is_nil(list.rows[1].shadow)
    end)

    it("are not there without Eltruism and WindTools", function()
        local client = NewClient()
        local help = client:Help()
        client:Tick()
        assert.is_nil(help.shadow)
    end)
end)

describe("the options page", function()
    it("greys out the shadow switch without Eltruism and WindTools", function()
        assert.is_true(NewClient():LoadOptions().args.shadow.disabled())
        assert.is_false(NewClient({ windtools = true }):LoadOptions().args.shadow.disabled())
    end)

    it("keeps each switch in the profile", function()
        local client = NewClient()
        client:Set("opaque", true)
        assert.is_true(client.E.db.ElvUI_QuickFoodBarSkin.opaque)
        assert.is_true(client:LoadOptions().get({ "opaque" }))
    end)
end)
