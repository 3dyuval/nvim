# Bento

Buffer menu that floats at the middle left of the screen. Each buffer gets a
one-character label for quick switching. The tabline itself is bufferline's.

Config: `fnl/plugins/bento.fnl` (`ui.mode = "floating"`, ordered by last access).

## Keymaps

| Key | Action |
|-----|--------|
| `<C-;>` | Open the menu with labels |
| `<C-;>` `<C-;>` | Switch to the last accessed buffer |
| `<Esc>` | Collapse the menu |
| `[` / `]` | Previous / next page |
| label | Open that buffer |

With the menu open, press an action key and then a label:

| Key | Action |
|-----|--------|
| `<CR>` | Open (the default) |
| `<BS>` | Delete |
| `\|` | Open in a vertical split |
| `_` | Open in a horizontal split |
| `*` | Lock or unlock (shown as 🔒, protected from auto-deletion) |

`<C-k>` / `<C-y>` go to the previous / next buffer without bento.
