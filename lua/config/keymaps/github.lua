-- [nfnl] fnl/config/keymaps/github.fnl
local _local_1_ = require("config.keymaps.register")
local register = _local_1_.register
local function pick(source, opts)
  local function _2_()
    local repo = require("utils.git").get_github_repo()
    return Snacks.picker[source](vim.tbl_extend("force", { repo = repo }, (opts or {})))
  end
  return _2_
end
local function issues_by_author()
  return pick("gh_issue", { author = vim.fn.input("Author: ") })()
end
local function add_comment()
  local api = require("snacks.gh.api")
  local actions = require("snacks.gh.actions")
  local meta = vim.b.snacks_gh
  local item
  if meta and meta.type and meta.repo and meta.number then
    item = api.get({ type = meta.type, repo = meta.repo, number = meta.number })
  else
    item = api.current_pr()
  end
  if item then
    return actions.actions.gh_comment.action(item, { items = { item } })
  else
    return vim.notify("Not in a GitHub PR/Issue buffer", vim.log.levels.WARN)
  end
end
register(
  "<leader>o",
  {
    i = {
      l = { cmd = pick("gh_issue"), desc = "Issues (open)" },
      i = { cmd = pick("gh_issue", { assignee = "@me" }), desc = "Issues (assigned to me)" },
      a = { cmd = pick("gh_issue", { state = "all" }), desc = "Issues (all - open + closed)" },
      c = { cmd = pick("gh_issue", { state = "closed" }), desc = "Issues (closed)" },
      b = { cmd = issues_by_author, desc = "Issues (filter by author)" },
    },
    p = {
      l = { cmd = pick("gh_pr"), desc = "PRs (open)" },
      a = { cmd = pick("gh_pr", { state = "all" }), desc = "PRs (all - open + closed + merged)" },
      m = { cmd = pick("gh_pr", { state = "merged" }), desc = "PRs (merged only)" },
      c = { cmd = pick("gh_pr", { state = "closed" }), desc = "PRs (closed only)" },
      d = { cmd = pick("gh_pr", { draft = true }), desc = "PRs (draft only)" },
    },
    a = { cmd = add_comment, desc = "Add comment" },
  }
)
return require("which-key").add({
  { "<leader>o", group = "GitHub" },
  { "<leader>oi", group = "Issues" },
  { "<leader>op", group = "Pull Requests" },
})
