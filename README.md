# GuildBankSearch

A search bar for the **Turtle WoW guild bank** (1.12.1 client).

![Searching for "bar": the bars on the current tab stay bright, everything else fades, and the tab buttons show 21 matches on the first tab and 2 on the last](screenshots/search-bar.webp)

Type part of an item name, and the bank shows you where it is:

- On the tab you're viewing, items that don't match fade out.
- Every tab button shows how many matches it holds, and tabs with none fade out. The bank loads all tabs when it opens, so you can see right away which tab to click.
- The search ignores case and matches any part of the name. Random-suffix items ("Bracers *of the Bear*") match on their full name.
- Enter or Esc leaves the box. Closing the bank clears the search.
- The box hides on the Log and Money Log tabs.

When nothing on the open tab matches, the tab buttons tell you where to look. Here the last tab holds 12 essences:

![Searching for "essence": nothing on the current tab matches, and the last tab's button shows 12 matches](screenshots/search-essence.webp)

## Installation

1. Download `GuildBankSearch-<version>.zip` from the [latest release](https://github.com/medarrow/GuildBankSearch/releases/latest).
2. Extract it into `World of Warcraft\Interface\AddOns\`, so the files end up in `Interface\AddOns\GuildBankSearch\`.
3. Restart the game (1.12 only finds new addon folders at startup).

## Compatibility

- Turtle WoW and other 1.12.1 servers that use Turtle's guild bank window (`Turtle_GuildBankUI`).
- Plain Lua 5.0 and the stock 1.12 API: no ClassicAPI, SuperWoW or other DLL needed.
- With [GW2_UI Vanilla](https://github.com/medarrow/GW2_UI-Vanilla)'s guild bank skin on, the box takes GW2's search box look (icon and clear button).

## How it works

The addon doesn't replace any of Turtle's files. It adds a step after `GuildBank:UpdateSlot` and `GuildBankFrame_OnHide`, and reads the item list Turtle already keeps in `GuildBank.items`. While a search is active it also refreshes twice a second, so names of items that weren't in the item cache yet show up once the client has them.

For macros and tests there is a small global:

```lua
GuildBankSearch.SetQuery("runecloth") -- same as typing into the box
GuildBankSearch.SetQuery("")          -- clear
```

## Building a release

```powershell
.\build.ps1
```

This writes `dist\GuildBankSearch-<version>.zip`, with the version read from the `.toc` file.

## License

[MIT](LICENSE)
