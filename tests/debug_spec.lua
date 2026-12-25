-- The log for _DebugLog (Debug.lua), on a stand-in for that addon's DLAPI.

describe("the debug log", function()
    local lines
    before_each(function()
        lines = {}
        _G.DLAPI = {
            DebugLog = function(tab, format, ...)
                lines[#lines + 1] = tab .. ": " .. format:format(...)
            end,
        }
    end)
    after_each(function()
        _G.DLAPI = nil
    end)

    it("has each of QuickFoodBar's windows as it is found, once, in a tab under the folder name", function()
        local client = NewClient({ name = "Tester" })
        client:Help()
        client:Tick()
        client:Tick()
        assert.are.equal("Tester: start~QuickFoodBar found", lines[1])
        local found = 0
        for _, line in ipairs(lines) do
            if line == "Tester: found~QuickFoodBarHelp" then found = found + 1 end
        end
        assert.are.equal(1, found)
    end)

    it("says when QuickFoodBar is not there", function()
        NewClient({ quickFoodBar = false })
        assert.are.same({ "ElvUI_QuickFoodBarSkin: WARN~start~not loaded: QuickFoodBar" }, lines)
    end)

    it("keeps a | from colouring the line, a ~ from ending a flag, and a % as it is", function()
        local log = NewClient().ns.Log
        lines = {}
        log("skin", "a | b ~8 100%")
        assert.are.same({ "ElvUI_QuickFoodBarSkin: skin~a || b ≈8 100%" }, lines)
    end)
end)
