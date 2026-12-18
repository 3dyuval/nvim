;; Pick a package.json script, run it, route output to the quickfix list with
;; file:line navigation. Package manager is detected from the lockfile next to
;; the package.json (bun > pnpm > yarn > npm).
(local M {})

(fn find-package-json [start]
  "Walk up from `start` dir, return the nearest package.json path or nil."
  (let [found (vim.fs.find "package.json"
                           {:upward true :type "file" :path start})]
    (. found 1)))

(fn detect-pm [dir]
  "Return the run prefix for the lockfile present in `dir`."
  (if (= 1 (vim.fn.filereadable (.. dir "/bun.lockb"))) ["bun" "run"]
      (= 1 (vim.fn.filereadable (.. dir "/bun.lock"))) ["bun" "run"]
      (= 1 (vim.fn.filereadable (.. dir "/pnpm-lock.yaml"))) ["pnpm" "run"]
      (= 1 (vim.fn.filereadable (.. dir "/yarn.lock"))) ["yarn" "run"]
      ["npm" "run"]))

(fn read-scripts [pkg-path]
  "Parse the scripts table from package.json; returns (scripts-table dir) or nil."
  (let [(ok data) (pcall vim.fn.readfile pkg-path)]
    (when ok
      (let [(ok2 parsed) (pcall vim.json.decode (table.concat data "\n"))]
        (when (and ok2 parsed parsed.scripts)
          (values parsed.scripts (vim.fs.dirname pkg-path)))))))

;; errorformat with %t (type) so the quickfix window colors the E/W sigil
;; (syntax/qf.vim -> qfError/qfWarning) and truncates messages natively.
(local efm
  (table.concat
    ["%f(%l\\,%c): %t%*[a-z] %m"              ; tsc:    src/a.ts(12,5): error TS2322: ...
     "%f:%l:%c: %t%*[a-z] %m"                 ; eslint: src/a.ts:12:5: error ...
     "%.%#at %*[^ ](%f:%l:%c)"                ; node stack: "    at fn (file:12:5)"
     "%.%#at %f:%l:%c"                        ; node stack: "    at file:12:5"
     "❯ %f:%l:%c"                             ; vitest stack line: "❯ file:12:5"
     " ❯ %f:%l:%c"                            ; vitest stack line: " ❯ file:12:5"
     "%-G%.%#"]                               ; ignore everything else
    ","))

(fn anchor-dir [dir script-cmd]
  "Scripts often `cd <sub> && ...`, so tool output paths are relative to <sub>,
  not the package.json dir. If the command leads with `cd X`, anchor there."
  (let [sub (and script-cmd (script-cmd:match "^%s*cd%s+([^%s&|;]+)"))]
    (if sub (vim.fs.normalize (.. dir "/" sub)) dir)))

(fn vitest-cmd? [script-cmd]
  (and script-cmd (or (script-cmd:find "vitest") (script-cmd:find "vite test"))))

(fn status->sigil [status]
  (match status
    :passed ["✓" :I]
    :failed ["✗" :E]
    :skipped ["○" :W]
    :pending ["○" :W]
    :todo ["○" :W]
    _ ["·" :W]))

(fn vitest-json->items [data _anchor]
  (let [items []]
    (each [_ suite (ipairs (or data.testResults []))]
      (each [_ a (ipairs (or suite.assertionResults []))]
        (let [loc (or a.location {:line 1 :column 1})
              [glyph qtype] (status->sigil a.status)
              name (or a.fullName "")
              dur (if a.duration (string.format " %dms" a.duration) "")
              fail-msg (when (= a.status "failed")
                         (let [m (or (?. a.failureMessages 1) "")]
                           (.. " — " (or (m:match "^[^\n]+") m))))]
          (table.insert items {:filename suite.name
                               :lnum (or loc.line 1)
                               :col (or loc.column 1)
                               :type qtype
                               :text (.. glyph " " name dur (or fail-msg ""))}))))
    items))

(fn count-by-type [items]
  (var e 0) (var w 0) (var i 0)
  (each [_ it (ipairs items)]
    (match it.type :E (set e (+ e 1)) :W (set w (+ w 1)) _ (set i (+ i 1))))
  (values e w i))

(fn finish [title items exit-code]
  (vim.fn.setqflist [] " " {:title title :items items})
  (if (> (length items) 0)
      (let [(e w i) (count-by-type items)]
        (vim.cmd "copen")
        (vim.notify (string.format "%s: %d passed, %d failed, %d skipped"
                                   title i e w)
                    (if (> e 0) vim.log.levels.WARN vim.log.levels.INFO)))
      (vim.notify (.. title ": done (exit " exit-code ", no tests)")
                  vim.log.levels.WARN)))

(fn run-vitest [pm dir script title env]
  "Run vitest with JSON reporter; parse results directly — no errorformat."
  (let [json-path (vim.fn.tempname)
        cmd [(. pm 1) (. pm 2) script "--" "--reporter=json"
             (.. "--outputFile=" json-path) "--no-color"]]
    (vim.system cmd {:cwd dir :text true :env env}
      (vim.schedule_wrap
        (fn [out]
          (let [(ok raw) (pcall vim.fn.readfile json-path)
                (ok2 data) (if ok (pcall vim.json.decode (table.concat raw "\n")) (values false nil))]
            (vim.fn.delete json-path)
            (if (not ok2)
                (vim.notify (.. title ": could not parse JSON report (exit " out.code ")")
                            vim.log.levels.WARN)
                (finish title (vitest-json->items data dir) out.code))))))))

(fn run-generic [pm dir script script-cmd title env]
  "Fallback: parse text output through errorformat (tsc, eslint, generic scripts)."
  (let [cmd [(. pm 1) (. pm 2) script]
        anchor (anchor-dir dir script-cmd)]
    (vim.system cmd {:cwd dir :text true :env env}
      (vim.schedule_wrap
        (fn [out]
          (let [lines (vim.split (.. (or out.stdout "") "\n" (or out.stderr "")) "\n")
                save-efm vim.o.errorformat]
            (set vim.o.errorformat efm)
            (vim.cmd (.. "lcd " (vim.fn.fnameescape anchor)))
            (vim.fn.setqflist [] " " {:title title :lines lines})
            (set vim.o.errorformat save-efm)
            (let [n (. (vim.fn.getqflist {:size 1}) :size)]
              (if (> n 0)
                  (do (vim.cmd "copen") (vim.notify (.. title ": " n " qf entries")))
                  (vim.notify (.. title ": done (exit " out.code ", no matches)")
                              (if (= out.code 0) vim.log.levels.INFO
                                  vim.log.levels.WARN))))))))))

(fn run-script [pm dir script script-cmd]
  "Run `<pm> run <script>` in dir, collect output into quickfix, open it."
  (let [title (.. (. pm 1) " " (. pm 2) " " script)
        env (vim.fn.environ)]
    (set env.NO_COLOR "1")
    (set env.FORCE_COLOR "0")
    (vim.notify (.. "Running: " title) vim.log.levels.INFO)
    (if (vitest-cmd? script-cmd)
        (run-vitest pm dir script title env)
        (run-generic pm dir script script-cmd title env))))

(fn runner-cmd [pm]
  "Local-binary runner per package manager."
  (match (. pm 1)
    :bun [:bunx]
    :pnpm [:pnpm :dlx]
    :yarn [:yarn :dlx]
    _ [:npx]))

(fn M.file-to-qf [test-file]
  "Run vitest for a single file; populate quickfix from the JSON report."
  (let [dir (or (vim.fs.root test-file [:vitest.config.ts :vitest.config.js
                                        :vite.config.ts :package.json])
                (vim.fn.getcwd))
        pm (detect-pm dir)
        title (.. "vitest " (vim.fn.fnamemodify test-file ":."))
        env (vim.fn.environ)
        json-path (vim.fn.tempname)
        runner (runner-cmd pm)
        cmd (vim.list_extend
              (vim.deepcopy runner)
              [:vitest :run test-file :--reporter=json
               (.. "--outputFile=" json-path) :--no-color])]
    (set env.NO_COLOR "1")
    (set env.FORCE_COLOR "0")
    (vim.notify (.. "Running: " title) vim.log.levels.INFO)
    (vim.system cmd {:cwd dir :text true :env env}
      (vim.schedule_wrap
        (fn [out]
          (let [(ok raw) (pcall vim.fn.readfile json-path)
                (ok2 data) (if ok (pcall vim.json.decode (table.concat raw "\n"))
                               (values false nil))]
            (vim.fn.delete json-path)
            (if (not ok2)
                (vim.notify (.. title ": could not parse JSON report (exit " out.code ")")
                            vim.log.levels.WARN)
                (finish title (vitest-json->items data dir) out.code))))))))

(fn M.pick []
  "Pick a script from the nearest package.json and run it to the quickfix list."
  (let [buf-dir (vim.fs.dirname (vim.api.nvim_buf_get_name 0))
        start (if (and buf-dir (not= buf-dir "")) buf-dir (vim.fn.getcwd))
        pkg (find-package-json start)]
    (if (not pkg)
        (vim.notify "No package.json found" vim.log.levels.WARN)
        (let [(scripts dir) (read-scripts pkg)]
          (if (not scripts)
              (vim.notify "package.json has no scripts" vim.log.levels.WARN)
              (let [pm (detect-pm dir)
                    items []]
                (each [name cmd (pairs scripts)]
                  (table.insert items {:text name :cmd cmd}))
                (table.sort items (fn [a b] (< a.text b.text)))
                (Snacks.picker.pick
                  {:source "pkg_scripts"
                   :items items
                   :format (fn [item _]
                             [[item.text :SnacksPickerLabel]
                              [(.. "  " (or item.cmd "")) :SnacksPickerComment]])
                   :confirm (fn [picker item]
                              (picker:close)
                              (when (and item item.text)
                                (run-script pm dir item.text item.cmd)))})))))))

M
