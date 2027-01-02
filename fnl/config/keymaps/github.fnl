(local {: register} (require :config.keymaps.register))

(fn pick [source opts]
  (fn []
    (let [repo ((. (require :utils.git) :get_github_repo))]
      ((. Snacks.picker source) (vim.tbl_extend :force {: repo} (or opts {}))))))

(fn issues-by-author []
  ((pick :gh_issue {:author (vim.fn.input "Author: ")})))

(fn add-comment []
  (let [api (require :snacks.gh.api)
        actions (require :snacks.gh.actions)
        meta vim.b.snacks_gh
        item (if (and meta meta.type meta.repo meta.number)
                 (api.get {:type meta.type :repo meta.repo :number meta.number})
                 (api.current_pr))]
    (if item
        (actions.actions.gh_comment.action item {:items [item]})
        (vim.notify "Not in a GitHub PR/Issue buffer" vim.log.levels.WARN))))

(register "<leader>o"
  {:i {:l {:cmd (pick :gh_issue)                   :desc "Issues (open)"}
       :i {:cmd (pick :gh_issue {:assignee "@me"}) :desc "Issues (assigned to me)"}
       :a {:cmd (pick :gh_issue {:state :all})     :desc "Issues (all - open + closed)"}
       :c {:cmd (pick :gh_issue {:state :closed})  :desc "Issues (closed)"}
       :b {:cmd issues-by-author                   :desc "Issues (filter by author)"}}
   :p {:l {:cmd (pick :gh_pr)                   :desc "PRs (open)"}
       :a {:cmd (pick :gh_pr {:state :all})     :desc "PRs (all - open + closed + merged)"}
       :m {:cmd (pick :gh_pr {:state :merged})  :desc "PRs (merged only)"}
       :c {:cmd (pick :gh_pr {:state :closed})  :desc "PRs (closed only)"}
       :d {:cmd (pick :gh_pr {:draft true})     :desc "PRs (draft only)"}}
   :a {:cmd add-comment :desc "Add comment"}})

((. (require :which-key) :add)
 [{1 :<leader>o :group "GitHub"}
  {1 :<leader>oi :group "Issues"}
  {1 :<leader>op :group "Pull Requests"}])
