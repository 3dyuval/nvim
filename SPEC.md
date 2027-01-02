# Neovim Movement Spec

> The model behind movement in this config, and the rules that keep it
> coherent. Bindings live in the code; this file explains how they fit together.
>
> `[HOLDS]` checked against the running config · `[UNTESTED]` read from the
> config, not exercised · `[BROKEN]` does not do what it is meant to.

## Vision

Movement is **directional first**. Four home-row keys, `h a e i`, mean left,
down, up and right. Other directional motions are one of these combined with a
**granularity**: the case or modifier says how far to go (character, structure,
fold, window).

Motions with a target rather than a direction are typed instead: `]` forward,
`[` back, and a letter for the target.

A new motion should be derivable from one of these two systems.

## Layer 1: Direction

```
h = left    a = down    e = up    i = right          (n, o, x)
```

```
D1: h/a/e/i map to native h/j/k/l in normal, operator-pending and visual
    mode. (fnl/config/keymaps/movement.fnl)                             [HOLDS]
D2: Native j/k/l are not directions. In normal mode j opens a line below,
    k is till, l is native. Use h/a/e/i in hints and docs.              [HOLDS]
D3: The meaning carries past motion: ge/ga increment and decrement
    (e = up, a = down). (fnl/plugins/dial.fnl)                          [HOLDS]
```

Operators compose with the base keys for free: `ya` yanks this line and the
one below.

## Layer 2: Granularity

```
rung          keys                     meaning                        mode
────────────  ───────────────────────  ─────────────────────────────  ─────
char          h a e i                  left, down, up, right          n o x
word          w / b                    next / previous word start     n o x
WORD          B / <M-o>                previous start / next end      n o x
till          k / K                    till char forward / backward   n o x
structural    H A E I                  out, next, previous, in        n
fold-walk     <M-h> / <M-i>            close and go out / open and in n
fold          zh zi / zH zI            close, open: one / all         n
brace         { / }                    previous / next curly brace    n o x
paragraph     ( / )                    previous / next blank line     n
change        <C-Up> / <C-Down>        previous / next change (G4)    n
half page     <PageUp> / <PageDown>    scroll and centre              n x
view line     <C-S-E> / <C-S-A>        scroll one line up / down      n
jumplist      o / O                    back / forward                 n
```

```
G1:  w and b are native. There is no "next WORD start": W inserts at the end
     of the line. Native e (end of word) is up.                         [HOLDS]
G2:  Capital HAEI moves by syntax tree (Treewalker): H out to the parent,
     I into the child, A next node, E previous node.                    [HOLDS]
G2a: A and E look for the nearest node at the same indentation, so they can
     cross into a neighbouring function. E moves out to the parent only when
     there is no such node above.                                       [HOLDS]
G2b: <M-h> closes the enclosing fold and moves out; <M-i> opens it and moves
     in. Both act on the enclosing node's first line, so they work from
     anywhere in the block. <M-a> and <M-e> are free.                   [HOLDS]
G2c: A closed fold is opaque to H and I. Landing in one moves on to the next
     node; with nowhere to go, the cursor returns to where it started.
     A and E stop on closed folds as usual.                             [HOLDS]
G3:  Folds are z plus the horizontal keys, capital for all. They drive Vim's
     native fold commands, so they agree with G2b and with crease.nvim, which
     provides the folds. (fnl/plugins/crease.fnl)                       [HOLDS]
G3a: { and } step through the curly braces of functions, classes and blocks,
     opening and closing (native [m / ]m). ( and ) step between blank lines
     (native { / }), in normal mode only, so d( and d) stay native sentence
     deletes. (fnl/config/keymaps/movement.fnl)                         [HOLDS]
G4:  <C-Up>/<C-Down> means previous / next change everywhere. What counts as
     a change depends on where you are:
       normal buffer    git hunk, staged or not (gitsigns)           [UNTESTED]
       diff mode        native [c / ]c                               [UNTESTED]
       diffview         conflict if the file has any, else hunk      [UNTESTED]
       explorer picker  file with git changes                           [HOLDS]
```

Key forms to reuse for a new motion:

```
capital H/A/E/I     structure
Alt + h/i           fold and walk
z + h/i             folds
Ctrl + Up/Down      changes (G4)
Ctrl + h/a/e/i      windows (Layer 4)
Ctrl+Alt + h/a/e/i  resize windows (Layer 4)
```

## Layer 3: Typed targets

`]x` goes to the next target and `[x` to the previous one.

```
key     target                                   mode     source
──────  ───────────────────────────────────────  ───────  ────────────────
f       function start                           n o x    treesitter
M       function end                             n o x    treesitter
p       parameter                                n o x    treesitter
a       attribute                                n o x    treesitter
u       fold                                     n o x    treesitter
] / [   diagnostic (]] and [[)                   n o x    movement.fnl
d       diagnostic                               n        LazyVim
e / w   error / warning                          n        LazyVim
q       Trouble item if open, else quickfix      n        movement.fnl
l       quickfix item                            n        movement.fnl
t       TODO comment                             n        movement.fnl
s       misspelled word (needs :set spell)       n        native
i       MCP virtual text                         n        movement.fnl
b       buffer                                   n        LazyVim
H       ]H last hunk, [H first hunk              n        git.fnl
```

```
K1: Treesitter targets come from one table, fnl/treesitter/textobjects.fnl,
    which also owns the matching text objects.                          [HOLDS]
K2: Some capitals move the item rather than the cursor: ]F/[F swap
    functions, ]P/[A swap parameters, ]B/[B move the buffer tab. The
    parameter pair is uneven: [P is not bound.                          [HOLDS]
K3: % jumps to the matching pair, and gs to the matching tag.           [HOLDS]
```

## Layer 4: Windows, buffers, tabs

```
<C-h/a/e/i>                   go to the window in that direction
<C-M-h/a/e/i>                 resize in that direction
<C-k> / <C-y>                 previous / next buffer
<C-S-PageUp> / <C-S-PageDown> previous / next buffer
<C-;>                         pick a buffer (bento)
<C-PageUp> / <C-PageDown>     previous / next kitty tab
```

```
P1: Window movement continues into the neighbouring kitty split at the edge
    of nvim. (fnl/plugins/smart-splits.fnl)                          [UNTESTED]
P2: Kitty keeps <C-PageUp/Down> for its own tabs; nvim never sees them.
    (~/.config/kitty/kitty.conf)                                     [UNTESTED]
P3: Keys that kitty also binds reach nvim only through the IS_NVIM rules in
    kitty.conf and passthrough.conf: Ctrl and Ctrl+Alt HAEI, <C-;>,
    <C-Up/Down>, <PageUp/Down>.                                      [UNTESTED]
```

## Text objects and operators

```
r = inner (native i)    t = around (native a)         (o, x)
```

```
O1: r and t take every native object: rw, t(, rp, t". rd/td and rD/tD are
    aliases for word and WORD. r`/t` select a fenced code block.
    (fnl/config/keymaps/textobjects.fnl)                                [HOLDS]
O2: Treesitter objects use the same prefixes: f function, c class,
    p parameter, l loop, t tag, a attribute; te is a self-closing tag.
    (fnl/treesitter/textobjects.fnl)                                    [HOLDS]
O3: d and c discard the text. x is the cut operator and fills the register:
    xrw, xx, and X to the end of the line. Pasting over a selection keeps the
    register. (fnl/config/keymaps/natives.fnl)                          [HOLDS]
O4: In visual mode X replaces each character (native r), since r is taken. [HOLDS]
O5: In normal mode r and t insert before and after the cursor, L at the start
    of the line, W and S at the end, j and J open a line below and above.
    (fnl/config/keymaps/insert.fnl)                                     [HOLDS]
O6: Undo is native: u, <C-r>, U. That leaves z free for folds.          [HOLDS]
```

## Precedence

```
Load order (fnl/config/keymaps.fnl):
  1. remove clashing LazyVim defaults
  2. require each config.keymaps.* module, in order
       textobjects comes last, so visual X replaces instead of cutting
  3. remove s in normal and visual mode
```

```
X1: When two modules bind the same key, the later one wins.             [HOLDS]
X2: Diffview binds its own keys per buffer. <C-Up>/<C-Down> keep their
    meaning (G4) and <C-a>/<C-e> still move between windows, but A and E
    become next and previous file, hiding the structural pair.
    (fnl/plugins/diffview-plus.fnl)                                  [UNTESTED]
X2a: The explorer picker keeps the directions: a is down, i expands a folder
    and h collapses it. <C-Up>/<C-Down> follow G4. Letters such as r, x, c
    and o act on files there instead. (lua/plugins/snacks.lua)       [UNTESTED]
X3: LazyVim sets its keys on VeryLazy and can overwrite ours. Use very-lazy
    from register.fnl for a key that must win.                       [UNTESTED]
X4: A plugin `keys` entry for a key that is also set elsewhere is a race. Bind
    each key in one place, and turn off a default with {1 lhs 2 false}. [HOLDS]
```

## Known gaps

```
B1: s should insert in normal mode and surround in visual mode. The last
    step of the load order removes both, leaving native s.             [BROKEN]
B2: j in visual mode still moves down, from a LazyVim default.         [BROKEN]
```

## Files

| File | Role |
|---|---|
| `fnl/config/keymaps.fnl` | Entry point and load order |
| `fnl/config/keymaps/movement.fnl` | Layers 1 and 2, most of Layer 3, buffer keys |
| `fnl/config/keymaps/textobjects.fnl` | `r`/`t` objects, visual `X` |
| `fnl/config/keymaps/natives.fnl` | Cut, delete and paste; native commands moved to `g` |
| `fnl/config/keymaps/insert.fnl` | Ways into insert mode |
| `fnl/config/keymaps/register.fnl` | `register` for leader groups, `very-lazy` helpers |
| `fnl/treesitter/textobjects.fnl` | Treesitter targets, objects and swaps |
| `fnl/plugins/smart-splits.fnl` | Window movement and resizing |
| `fnl/plugins/diffview-plus.fnl` | Keys inside diffview |
| `lua/plugins/snacks.lua` | Keys inside the explorer and other pickers |

## Adding a motion

1. Directional: pick from `h/a/e/i` and reuse a key form from Layer 2.
   Typed: pick a free letter for Layer 3.
2. Check what already uses the key: `:verbose nmap <key>`, then
   `make test-conflicts`.
3. Check that it still wins after startup (X3) and in buffers with their own
   keys, such as diffview (X2) and the explorer (X2a).
4. Press it, then record the rule here with the right status.
