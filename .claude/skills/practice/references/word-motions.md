# Word Motions Drill

Native word navigation, newly normalized on this HAEI config.

- `w` = next word start
- `b` = prev word start
- `B` = prev WORD start (WORD = whitespace-delimited)

Gotchas on this layout:
- `e` is **up** (HAEI direction), NOT word-end. Word-end motions (`e`/`ge`) are gone.
- `W` (next WORD) is still shadowed by insert-at-EOL — not drilled yet.

Open this file in Neovim and work each `---` section. Cursor start is the `^`.

---

## 1. Next word — `w`

- [ ] TODO: cursor at `^`, press `w` → (should land on start of next word)

```
local handler = function(req, res)
^
```

---

## 2. Next word, repeated — `w` `w` `w`

- [ ] TODO: cursor at `^`, press `w` three times → (should step start-to-start across three words)

```
const result = pipe(parse, validate, render)
^
```

---

## 3. Prev word — `b`

- [ ] TODO: cursor at `^`, press `b` → (should land on start of the previous word)

```
const result = pipe(parse, validate, render)
                                        ^
```

---

## 4. Prev word, repeated — `b` `b`

- [ ] TODO: cursor at `^`, press `b` twice → (should walk back two word-starts)

```
return state.items.filter(Boolean)
                          ^
```

---

## 5. Next vs prev round-trip — `w` then `b`

- [ ] TODO: cursor at `^`, press `w` then `b` → (should return to where you started)

```
export default defineConfig({})
       ^
```

---

## 6. Prev WORD — `B`

WORD is whitespace-delimited, so punctuation does not break it.

- [ ] TODO: cursor at `^`, press `B` → (should jump to start of the whole dotted chain, past the dots)

```
foo.bar.baz(qux)
                ^
```

---

## 7. `b` vs `B` — same text, different stop

- [ ] TODO: cursor at `^`, press `b` → (should stop at the nearest word piece, broken by punctuation)
- [ ] TODO: reset cursor at `^`, press `B` → (should skip past punctuation to the WORD start)

```
a.b.c.d
      ^
```
