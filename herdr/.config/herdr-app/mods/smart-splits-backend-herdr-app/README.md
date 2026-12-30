# smart-splits-backend-herdr-app

A herdr-app mod that gives your Neovim/Vim-style smart-splits keybindings a home inside Herdr: pane navigation and resizing.

Bind keys in `keys.json`'s `terminal` section. When Neovim or Vim is focused, the mod sends the key straight to the terminal so smart-splits.nvim handles it. Otherwise Herdr moves or resizes the focused pane — and when there's nothing to act on, it sends the key back to the terminal.

## Add it to your layout

The mod's `mod.json` sets `"place": "none"`, so it never docks on its own. Add a zero-size block to any layout you want it active in (for example `layouts/main.json`):

```json
{
  "id": "smart-splits",
  "type": "block",
  "content": { "mod": "smart-splits-backend-herdr-app" },
  "size": { "px": 0 }
}
```

The mod only receives keys while the shown layout contains its block.

## Bind keys

In `keys.json`, under `"terminal"`, bind the eight commands. Example:

```json
{
  "terminal": {
    "ctrl-h": "smart-splits-backend-herdr-app.move-left",
    "ctrl-j": "smart-splits-backend-herdr-app.move-down",
    "ctrl-k": "smart-splits-backend-herdr-app.move-up",
    "ctrl-l": "smart-splits-backend-herdr-app.move-right",
    "alt-left": "smart-splits-backend-herdr-app.resize-left",
    "alt-down": "smart-splits-backend-herdr-app.resize-down",
    "alt-up": "smart-splits-backend-herdr-app.resize-up",
    "alt-right": "smart-splits-backend-herdr-app.resize-right"
  }
}
```

Each binding's key is also what gets sent to Neovim/Vim when it's focused, and what falls back to the terminal when Herdr has nothing to move or resize.

## How it behaves

| Focused program   | What happens                                                                           |
| ----------------- | -------------------------------------------------------------------------------------- |
| Neovim / Vim      | The bound key is sent to the terminal; smart-splits.nvim handles navigation/resizing.  |
| Anything else     | Herdr moves (`pane.go`) or resizes (`pane.resize`) the focused pane in that direction. |
| Nothing to act on | The key is sent back to the terminal as a fallback.                                    |

The mod renders an invisible block (`w(0).h(0)`) and runs its logic entirely through `nextCommand()`, so there's nothing to configure in the UI beyond the layout block and key bindings.

## Neovim config

Tell smart-splits.nvim to hand off to Herdr when it reaches a pane edge, so
the same `Ctrl-h/j/k/l` keys move between Herdr panes instead of wrapping
inside Neovim:

```lua
require("smart-splits").setup {
    mux = {
        backend = {
            "smart-splits-backend-herdr-app",
        },
    },
}
```

With this, `ctx.direction` is one of `left`, `down`, `up`, `right`, matching
the `pane.go` directions Herdr accepts. The mod still sends the key straight
to Neovim when it's focused, so navigation inside Neovim works as usual; only
edge crossings fall through to Herdr.

## Check it

```sh
herdr-app check ~/.config/herdr-app/mods/smart-splits-backend-herdr-app
```
