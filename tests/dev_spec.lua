-- Screenshots for development (Dev.lua): only in a copy straight from the repository, never in a
-- release, off until switched on.

---A development copy with the screenshots switched on.
---@param opts TestClientOptions?
---@return table client, table dev its options
local function shooting(opts)
    opts = opts or {}
    opts.dev = true
    local client = NewClient(opts)
    local dev = client:LoadOptions().args.dev.args
    assert.is_false(dev.on.get(), "off until switched on")
    dev.on.set(nil, true)
    return client, dev
end

---The kinds shot so far.
---@param client table
---@return table<string, string>
local function shots(client)
    return client.E.global.ElvUI_QuickFoodBarSkin.dev.shots
end

describe("development screenshots", function()
    it("take one of the list as it comes up, once per style, with the time kept", function()
        local client = shooting()
        client.list:Show()
        assert.are.equal("|cff888888[ElvUI_QuickFoodBarSkin dev] QuickFoodBarList, neutral|r", client.printed[1])
        assert.are.equal(0, client.screenshots, "not before it is drawn")
        client:Advance(3)
        client.list:Hide()
        client.list:Show()
        client:Advance(3)
        assert.are.equal(1, client.screenshots)
        assert.is_string(shots(client)["QuickFoodBarList, neutral"])
        QuickFoodBarDB.style = "blizzlike"
        client.list:Hide()
        client.list:Show()
        client:Advance(3)
        assert.are.equal(2, client.screenshots)
    end)

    it("take one of a window that is up when it is found, and wait two seconds between two", function()
        local client, dev = shooting()
        local help, export = client:Help(), client:Export()
        client:Tick()
        client:Advance(3)
        assert.are.equal(1, client.screenshots, "the second came too soon")
        for _, window in ipairs({ help, export }) do
            window:Hide()
            window:Show()
        end
        client:Advance(3)
        assert.are.equal(2, client.screenshots)
        dev.forget.func()
        assert.is_nil(next(shots(client)))
    end)

    it("take none while switched off", function()
        local client = NewClient({ dev = true })
        client.list:Show()
        client:Advance(3)
        assert.are.equal(0, client.screenshots)
    end)

    it("are not there in a release", function()
        local client = NewClient()
        assert.is_nil(client.ns.DevOptions)
        assert.is_nil(client:LoadOptions().args.dev)
    end)
end)
