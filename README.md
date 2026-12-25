# ElvUI QuickFoodBar Skin

An ElvUI plugin that puts Marten Elfving's **QuickFoodBar** (one key that lists your food and drink)
in ElvUI's look, for WoW: Forever.

> [!NOTE]
> **Inspiration:** I use QuickFoodBar in an ElvUI interface and wanted its list to look like the
> rest of it.

QuickFoodBar has three styles of its own, and this follows the one you picked there:

- **Neutral**: every row and tab on ElvUI's backdrop, the icon and the key with ElvUI's border. The
  row under the mouse is lit in ElvUI's value colour, and so is its key.
- **Blizzlike**: the whole list on one ElvUI panel, without the parchment and gold. The icons get
  ElvUI's border, and a lit row a flat glow in the value colour.
- **Hypermodern**: stays as it is. It is flat already and has an accent colour you choose yourself.

The previews of the list, in Edit Mode and in the first-use window, look the same as the list. The
first-use, help and export windows are in ElvUI's look in every style.

With Eltruism or WindTools loaded and that addon's own shadows on, the Blizzlike panel and the
windows get its shadow.

## Use

`/ec` > **QuickFoodBar Skin**: opaque or see-through, and the shadows.

## How it works

QuickFoodBar has no skin API and keeps everything in its private namespace; only its list and its
windows have global names.

- `QuickFoodBar.lua` finds the frames. The list is there at login. The previews and the windows are
  made on first use, so ten times a second it looks for the ones still awaited, and stops when it
  has them all.
- `Skin.lua` knows a part of the list by the fields QuickFoodBar gives it (`Skin.Kind`) and paints it
  once. QuickFoodBar sets the list's size each time it has laid the rows out, and that is when new
  rows are painted: before they are on the screen, with nothing running in between. The list never
  opens in combat, so the rows, which are secure buttons, are only touched outside it.
- The size of the text is left alone: QuickFoodBar measures it to place the rows.
- The shadows come from [LibElvLook-1.0](https://github.com/Langmans/LibElvLook-1.0), which reads
  Eltruism's and WindTools' options and makes the shadow as that addon does.
- `Debug.lua` logs what the plugin finds, with _DebugLog installed: a tab of its own under `/dl`.

Everything is painted again after `E:UpdateMedia` and after an option changes.

## Development

`lua tests/check.lua` runs StyLua, WoW Lua LS, the busted specs and the coverage check (100%).
`tests/setup-lua.ps1` sets up Lua 5.1 and the test rocks in `.lua\`. Before the tests, `Libs/` is
fetched from the `.pkgmeta` externals, at the tag a release packs. `InGame/Tests.lua` holds
WoWUnit tests that check, in the game, what the specs' test client assumes about ElvUI and
QuickFoodBar; it is only in development builds.

So is `Dev.lua`: with "Dev screenshots" on under `/ec` > QuickFoodBar Skin, the first time each of
QuickFoodBar's frames comes up painted (its list once per style), it says so in chat and takes a
screenshot.

## License

MIT, see [LICENSE](LICENSE).
