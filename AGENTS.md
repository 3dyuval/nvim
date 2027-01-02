## Neovim Graphite Config

IMPORTANT! DO NOT EDIT lua/ files directly - only fnl/
(auto compiles with nfnl)
See `.claude/skills/nvim-config/SKILL.md` for full context.

### Quick Reference

**Layout:** HAEI navigation (H=left, A=down, E=up, I=right), T=inner, L=around

**Before commits:**
```bash
make format && make test
```

**Keymap syntax:** In `fnl/config/keymaps/`, use `vim.keymap.set`, or `register` for a leader group (`:cmd "<Cmd>Command<CR>"`)

- After editing `fnl/`, compile with `make compile`
- Do not add comments to source code unless absolutely necessary
