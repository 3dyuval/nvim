;; Read ~/learn/.meta (canonical mateodelnorte/meta JSON) and normalize
;; projects into a flat list. No caching — reload is just re-parse.

(local M {})

(local default-root (vim.fn.expand "~/learn"))

(fn read-file [path]
  (let [fd (vim.uv.fs_open path :r 420)]
    (when fd
      (let [stat (vim.uv.fs_fstat fd)
            data (vim.uv.fs_read fd stat.size 0)]
        (vim.uv.fs_close fd)
        data))))

(fn normalize-entry [name value root]
  (let [repo (if (= (type value) :string) value
                 (= (type value) :table) (. value :repo))
        path (.. root "/" name)
        present (not= nil (vim.uv.fs_stat path))]
    {: name : path : repo : present}))

(fn find-root [?start]
  "Conform-style upward discovery: return the first ancestor of `start`
  that contains a `.meta`, else nil."
  (vim.fs.root (or ?start (vim.fn.getcwd)) [:.meta]))

(fn load [?root]
  "Return a list of {name path repo present}, in insertion order from .meta.
  If no root is given, walk up from cwd (conform-style); fall back to
  `default-root`. Empty list on missing / unreadable / malformed file."
  (let [root (or ?root (find-root) default-root)
        meta-path (.. root "/.meta")
        raw (read-file meta-path)]
    (if (not raw)
        []
        (let [(ok parsed) (pcall vim.json.decode raw)]
          (if (or (not ok) (not parsed) (not parsed.projects))
              []
              (let [out []]
                (each [name value (pairs parsed.projects)]
                  (table.insert out (normalize-entry name value root)))
                (table.sort out (fn [a b] (< a.name b.name)))
                out))))))

(set M.load load)
(set M.find_root find-root)
(set M.default_root default-root)
M
