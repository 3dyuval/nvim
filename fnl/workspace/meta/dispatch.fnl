;; v1 stub: resolve a project by name and act on it. For now, just cd + edit.
;; Provider dispatch (diffview, gitgraph, etc.) lands here in v2.

(local M {})
(local source (require :workspace.meta.source))

(fn find [name projects]
  (var hit nil)
  (each [_ p (ipairs projects) &until hit]
    (when (= p.name name) (set hit p)))
  hit)

(fn run [name]
  (let [projects (source.load)
        p (find name projects)]
    (if (not p)
        (vim.notify (.. "metaview: no project " name) vim.log.levels.WARN)
        (not p.present)
        (vim.notify (.. "metaview: " name " not cloned at " p.path)
                    vim.log.levels.WARN)
        (do
          (vim.cmd (.. "tcd " (vim.fn.fnameescape p.path)))
          (vim.cmd "edit .")))))

(set M.run run)
M
