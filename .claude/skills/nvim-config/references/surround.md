# Surround Configuration

Config: `fnl/plugins/surround.fnl`; visual keys in `fnl/config/keymaps/surround.fnl`.

## Keymaps

### Normal Mode
| Key | Action |
|-----|--------|
| `ys{motion}{char}` | Surround motion |
| `yss{char}` | Surround current line |
| `yS{motion}{char}` | Surround motion (with newlines) |
| `ySS{char}` | Surround current line (with newlines) |

### Visual Mode
| Key | Action |
|-----|--------|
| `gS{char}` | Surround selection on new lines (e.g. `VgS(`) |
| `s{char}` | Surround selection — see Known Issues |

### Delete and Change
| Key | Action |
|-----|--------|
| `ds{char}` | Delete surround (`dst` for a tag) |
| `cs{old}{new}` | Change surround |
| `cS{old}{new}` | Change surround, on new lines |

### Insert Mode
| Key | Action |
|-----|--------|
| `<C-g>s` | Insert surround |
| `<C-g>S` | Insert surround (with newlines) |

## Surround Characters

### Brackets (custom spacing: opening=no space, closing=space)
| Char | Result |
|------|--------|
| `(` | `(text)` |
| `)` | `( text )` |
| `[` | `[text]` |
| `]` | `[ text ]` |
| `{` | `{text}` |
| `}` | `{ text }` |
| `<` | `<text>` |
| `>` | `< text >` |

### Quotes (default behavior)
| Char | Result |
|------|--------|
| `"` | `"text"` |
| `'` | `'text'` |

### Markdown (custom)
| Char | Result |
|------|--------|
| `*` | `**text**` (bold) |
| `_` | `_text_` (italic) |
| `~` | `~text~` (strikethrough) |
| `` ` `` | `` `text` `` (inline code, plugin default) |

### Treesitter (delete and change targets)
`tf`/`rf` function, `tc`/`rc` class, `tp`/`rp` parameter, `tl`/`rl` loop,
`ts`/`rs` scope, `tt`/`rt` tag.

### Prompts
| Char | Prompt | Example |
|------|--------|---------|
| `t` | Tag name | `<div>text</div>` |
| `f` | Function name | `func(text)` |
| `i` | Custom delimiter | `("text")` or `<tag>text</tag>` |

The `i` surround handles:
- Tags: input `<div>` or `div` → `<div>...</div>`
- Delimiter pairs: input `("` → mirrors to `("...")"`

## Aliases
| Alias | Target |
|-------|--------|
| `a` | `>` |
| `b` | any bracket `( [ { <` (adds tight parentheses) |
| `B` | `}` |
| `r` | `]` |
| `q` | any quote (`"`, `'`, `` ` ``) |
| `s` | any surround |

## Known Issues

Visual `s` is bound in `fnl/config/keymaps/surround.fnl`, but the last lines of
`fnl/config/keymaps.fnl` delete `s` in normal and visual mode, so it currently
does what Vim does by default.

## Buffer Exclusions

Surround is off only in non-modifiable buffers (`disable-surround` in
`fnl/plugins/surround.fnl`).
