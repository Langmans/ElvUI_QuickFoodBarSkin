---@meta
-- Editor-only types: the parts of ElvUI, Eltruism, WindTools and QuickFoodBar the plugin
-- touches, as their own code defines them, and the plugin's own tables. Not in the .toc, not in
-- releases.

---ElvUI's global: { E, L, V, P, G }; the plugin uses the engine and the profile defaults.
---@class ElvUIGlobal
---@field [1] ElvUIEngine
---@field [4] table<string, table> profile defaults (P)
---@field [5] table<string, {dev: QuickFoodBarSkinDev}> global defaults (G)

---@type ElvUIGlobal
ElvUI = nil

---An ElvUI colour: a table with r, g, b and sometimes a.
---@class ElvUIColor
---@field r number
---@field g number
---@field b number
---@field a? number

---@class ElvUIMedia
---@field bordercolor ElvUIColor
---@field rgbvaluecolor ElvUIColor

---@class ElvUIEngine
---@field media ElvUIMedia
---@field db table<string, any> the profile; the plugin's settings under its folder name
---@field global table<string, {dev: QuickFoodBarSkinDev}>
---@field public private table<string, any> the private settings
---@field Libs {ACH: LibAceConfigHelper}
---@field Options {args: table<string, table>}
---@field NewModule fun(self: ElvUIEngine, name: string, ...: string): QuickFoodBarSkinModule
---@field RegisterModule fun(self: ElvUIEngine, name: string)
---@field GetModule fun(self: ElvUIEngine, name: string): any
---@field UpdateMedia fun(self: ElvUIEngine, mediaType: string?)

---@class QuickFoodBarSkinModule
---@field GetName fun(self: QuickFoodBarSkinModule): string
---@field SecureHook fun(self: QuickFoodBarSkinModule, object: table, method: string, handler: string)

---ElvUI's Skins module (Skins.lua): the handlers the plugin uses.
---@class ElvUISkins
---@field HandleButton fun(self: ElvUISkins, button: Frame, strip: boolean?)
---@field HandleCloseButton fun(self: ElvUISkins, button: Frame)
---@field HandleCheckBox fun(self: ElvUISkins, checkBox: Frame)
---@field HandleFrame fun(self: ElvUISkins, frame: Frame)
---@field HandleIcon fun(self: ElvUISkins, icon: Texture, backdrop: boolean?)
---@field HandleScrollBar fun(self: ElvUISkins, scrollBar: Frame)

---@class LibElvUIPlugin
---@field RegisterPlugin fun(self: LibElvUIPlugin, name: string, callback: fun())

---ElvUI's LibAceConfigHelper: the option builders the page uses.
---@class LibAceConfigHelper
---@field Group fun(self: LibAceConfigHelper, name: string, desc: string?, order: number, childGroups: string?, get: function?, set: function?, disabled: function?): {args: table<string, table>}
---@field Toggle fun(self: LibAceConfigHelper, name: string, desc: string?, order: number, tristate: boolean?, confirm: boolean?, width: (string|number)?, get: function?, set: function?, disabled: function?, hidden: function?): table
---@field Description fun(self: LibAceConfigHelper, name: string, order: number): table

---ElvUI's Toolkit adds these to every frame; SetTemplate brings the backdrop's.
---@class Frame
---@field SetTemplate fun(self: Frame, template: string?)
---@field CreateBackdrop fun(self: Frame, template: string?)
---@field backdrop? Frame the frame CreateBackdrop made
---@field customBackdropAlpha? number how see-through ElvUI makes the backdrop, over its own setting
---@field SetBackdropBorderColor fun(self: Frame, r: number, g: number, b: number, a: number?)

---@class FontString
---@field FontTemplate fun(self: FontString, font: string?, size: number?, style: string?)

---QuickFoodBar's saved settings.
---@type {style: string}
QuickFoodBarDB = nil

---A child of QuickFoodBar's list, by the fields the skin knows it by.
---@class QuickFoodBarPart : Frame
---@field KeyCap? Frame
---@field Key? FontString
---@field Bg? table
---@field Glow? Texture
---@field Accent? table
---@field IconEdge? Texture
---@field Slot? Texture
---@field Icon? Texture
---@field Edges? Texture[]
---@field ShowState? function
---@field SetTitle? function
---@field Title? FontString

---A row of the Neutral style (ui/skins/Neutral.lua).
---@class QuickFoodBarNeutralRow : Button
---@field Bg Texture
---@field Glow Texture lit: a glow that fades to the right
---@field Accent Texture lit: a bar on the left
---@field IconEdge Texture behind the icon, a pixel larger
---@field KeyCap Frame
---@field Key FontString
---@field SetSelected fun(self: QuickFoodBarNeutralRow, selected: boolean)

---A row of the Blizzlike style (ui/skins/Blizzlike.lua).
---@class QuickFoodBarSlotRow : Button
---@field Icon Texture
---@field Slot Texture Blizzard's item slot border
---@field Glow Texture lit
---@field SlotGlow? Texture lit, on the icon: the Action bar variant

---A tab of either (ui/Chrome.lua's BoxTab).
---@class QuickFoodBarTab : Button
---@field active? boolean
---@field ShowState fun(self: QuickFoodBarTab, hover: boolean)

---@class QuickFoodBarScroll : ScrollFrame
---@field ScrollBar Frame

---@class QuickFoodBarExport : Frame
---@field Edit EditBox

---@class QuickFoodBarStyleButton : Button
---@field value string

---@class QuickFoodBarWelcome : Frame
---@field SetKey Button
---@field ActionBar Button
---@field Okay Button
---@field Styles QuickFoodBarStyleButton[]
---@field DontShow CheckButton

---LibElvLook-1.0, the part the plugin calls. Libs/ is left out of the LS (.wowluarc.json): the
---library's own annotations declare ElvUI as possibly nil, which this plugin requires.
---@class LibElvLook
---@field HasShadowAddon fun(self: LibElvLook): boolean whether Eltruism or WindTools is loaded
---@field SetShadow fun(self: LibElvLook, frame: Frame, wanted: boolean?): boolean shows or hides the shadow

---The plugin's settings in the profile (Core.lua's P[NAME]).
---@class QuickFoodBarSkinSettings
---@field opaque boolean the list and windows without ElvUI's see-through alpha
---@field shadow boolean Eltruism's or WindTools' shadow round the panel and the windows

---Skin.lua.
---@class QuickFoodBarSkinSkin
---@field kinds table<string, string>
---@field Kind fun(frame: Frame): string?
---@field List fun(list: Frame)
---@field Window fun(frame: Frame)
---@field Export fun(frame: Frame)
---@field Welcome fun(frame: Frame)
---@field Refresh fun()

---_DebugLog's global (a window of log tabs); nil when it is not loaded.
---@class DebugLogApi
---@field DebugLog fun(tab: string, format: string, ...: string) adds a line to the tab, made on first use

---@type DebugLogApi?
DLAPI = nil

---The addon's private namespace, shared by its files.
---@class QuickFoodBarSkinNamespace
---@field NAME string
---@field loaded? boolean QuickFoodBar is loaded; without it only Core.lua runs
---@field db fun(): QuickFoodBarSkinSettings
---@field Update fun()
---@field InsertOptions fun()
---@field Skin QuickFoodBarSkinSkin
---@field QuickFoodBar {Start: fun()}
---@field Log fun(category: string, text: string, problem: string?)

---A window in the in-game tests, once ElvUI gave it a backdrop.
---@class QuickFoodBarSkinWindow : Frame
---@field GetBackdropColor fun(self: QuickFoodBarSkinWindow): number, number, number, number

---What Dev.lua keeps: the switch, and when each kind was shot, which finds its screenshot.
---@class QuickFoodBarSkinDev
---@field on boolean
---@field shots table<string, string>
