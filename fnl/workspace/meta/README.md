# MetaView — PRD

A yazi-style multi-repo dashboard for `~/learn`, rendered with `mochi.nvim`. The left pane lists repos from a canonical `meta` config file (`~/learn/.meta`, JSON). The right pane is a **host window** that external plugins (diffview, gitgraph, snacks, octo, …) render into, scoped to the hovered repo. MetaView is a compositor, not a renderer.

`.meta` is a strict, read-only input. All MetaView configuration lives in **one Lua file** passed to `setup()`.

## Mental model: yazi

- **List** = yazi's file pane. Hover moves selection.
- **Host pane** = yazi's previewer slot. On hover, MetaView tears down the previous provider, scopes CWD to the hovered repo, and hands the pane to the new provider.
- **Providers** = yazi's openers / previewers: plain neovim commands, Lua calls, or other plugins. Shipped with sensible defaults, fully overridable.
- **No persistent state.** The dashboard is a pure projection of `.meta` + selection + merged config. Reload == re-read the file.

## Goals

- Browse all repos under `~/learn` from one Neovim entry point.
- Zero coupling to `.meta` beyond reading it: canonical `mateodelnorte/meta` JSON, untouched.
- Rich per-repo views **without writing view modules** — compose existing plugins via config.
- One Lua config entry point. Snacks-style deep-merge: global defaults, per-project overrides.

## Non-goals

- Replacing `meta`'s CLI (clone, update, worktree). Read-only over the workspace.
- Writing or extending `.meta`. MetaView never touches that file.
- Persisting notes, progress, timers.
- Multi-workspace support. Scope is `~/learn` only for v1.
- Shipping a library of built-in views. One default provider; everything else is user config.

## Source of truth: `.meta`

Canonical `mateodelnorte/meta` format — **JSON**, single file at `~/learn/.meta`:

```json
{
  "projects": {
    "leetcode-practice": "git@github.com:you/leetcode.git",
    "my-site":           "git@github.com:you/site.git"
  }
}
```

Loading: `vim.uv.fs_stat` + read + `vim.json.decode`. No YAML dep, no `meta` CLI dep.

Repo path resolves to `~/learn/<key>`. `vim.uv.fs_stat` on the directory decides whether to render it as "present" or "missing".

MetaView never writes to `.meta`. Any MetaView-specific configuration (providers, overrides, options) lives in the Lua config described below — fully decoupled.

## Config: one Lua file

All configuration is a single table passed to `require("workspace.meta").setup{...}`. No sidecar JSON, no `.metaview.*` file. Example:

```lua
require("workspace.meta").setup({
  root = vim.fn.expand("~/learn"),

  view = {
    provider = "default",
    opts = {},
  },

  providers = {
    default  = { lua = "workspace.meta.providers.default" },
    diffview = { cmd = "DiffviewOpen" },
    gitgraph = { lua = "gitgraph.draw" },
    snacks   = { lua = "snacks.picker.files" },
  },

  projects = {
    ["leetcode-practice"] = { view = { provider = "snacks" } },
    ["my-site"]           = { view = { provider = "diffview", opts = { ref = "HEAD~5" } } },
  },
})
```

Precedence (deep-merged, snacks-style):
`projects[name].view` > `view` > built-in default.

Because config is Lua, providers can also be inline functions (`fn = function(repo, pane, opts) ... end`), which JSON could not express.

## Layout

Two mochi windows, yazi-style ratios:

```
+----------------+-------------------------------------------+
| repos          | host pane (provider renders here)         |
|                |                                           |
| > leetcode     |                                           |
|   my-site      |                                           |
|   nvim-practice|                                           |
+----------------+-------------------------------------------+
```

- **Left:** one line per project, `name` + "missing" badge if not on disk.
- **Right (host):** allocated window + scratch buffer. On selection, MetaView `chdir`s to the repo (window-local) and invokes the resolved provider.

### Provider takeover

Some providers want their own layout (diffview opens 2–3 splits, snacks picker opens a floating window). A provider declares `takes_layout = true`; when active, MetaView collapses the right-hand column and the provider owns the full non-list area. Leaving the provider restores the host pane.

## Provider contract

A provider in config is one of:

| Shape | Meaning |
|-------|---------|
| `{ cmd = "DiffviewOpen" }`  | Execute ex-command in the host window, with `cwd` = repo path |
| `{ lua = "foo.bar.baz" }`   | `require("foo.bar").baz(repo, pane, opts)` |
| `{ fn = function(...) end }`| Inline Lua function |

All receive:

```lua
repo = {
  name = "leetcode-practice",
  path = "/home/yuv/learn/leetcode-practice",
  repo = "git@github.com:...",   -- from .meta value
  present = true,                -- directory exists
}

pane = {
  buf, win,
  clear       = function() end,  -- wipes host buf, restores scratch
  set_keymap  = function(lhs, rhs, desc) end,  -- scoped to this view
  takes_layout = false,          -- set true to request takeover
  on_leave    = function(cb) end,  -- register teardown
}
```

## Lifecycle events

Userland hooks:

```lua
require("workspace.meta").on("select", function(repo, pane) end)
require("workspace.meta").on("leave",  function(repo, pane) end)
require("workspace.meta").on("reload", function() end)
```

Internally these drive provider dispatch; users can tap them for logging, statusline integration, etc.

## Interactions

Default bindings (all overridable through the Lua config):

| Key | Action |
|-----|--------|
| `j` / `k` | Move selection up/down (debounced hover) |
| `<CR>` | `:tcd <repo.path>` then `:edit .` — i.e. "enter" the repo |
| `gx` | Open `repo.repo` URL in browser |
| `r` | Reload `.meta` |
| `<Tab>` | Focus the other pane |
| `?` | Help float — lists active provider's registered keymaps |

Providers register their own keymaps via `pane.set_keymap`; bound only while that view is active, torn down on selection change.

## What MetaView owns vs. delegates

**Owns:**
- Read `.meta`
- Merge Lua config
- Left list buffer + selection
- Allocate host window/buffer
- `cwd` scoping per selection
- Lifecycle events
- Reload on file change (`vim.uv.fs_event`)
- Default provider (README preview + `git status --porcelain`)

**Delegates:**
- All rich rendering (diffview, gitgraph, markdown, pickers, …)
- Any per-view state
- Any non-default keymaps

## Module layout

```
fnl/workspace/meta/
  init.fnl          -- setup, :MetaView command, public API (on, open)
  config.fnl        -- validate + deep-merge user config
  source.fnl        -- read .meta, normalize projects
  layout.fnl        -- mochi window setup, host pane allocation
  list.fnl          -- left buffer render, selection, hover debounce
  dispatch.fnl      -- resolve provider for repo, invoke, handle takeover
  pane.fnl          -- pane object: clear, set_keymap, on_leave
  providers/
    default.fnl     -- README + git status fallback
```

Required-as `workspace.meta`. Compiles to `lua/workspace/meta/` via `nfnl`.

## Open questions (v1 → v2)

- **Hover debounce timing:** 50ms feels right from yazi; make configurable.
- **Provider takeover visual cue:** does the list column dim, or stay full-opacity? Probably dim.
- **Nested `.meta`:** a project value could itself be an object pointing at a nested workspace. v2.
- **Missing repos:** v1 just badges them; v2 could offer inline `git clone` via a provider.
- **Watch mode:** `fs_event` reloads on `.meta` change. v2: debounce + diff so selection survives.

## Dependencies

- `kawre/mochi.nvim` — layout + state (already in `fnl/plugins/mochi.fnl`)
- No other hard deps. Providers that reference `diffview`, `gitgraph`, `snacks` etc. simply no-op if those plugins aren't installed.
