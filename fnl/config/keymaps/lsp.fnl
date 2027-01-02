;; --- LSP keymap migration → Neovim 0.11 native gr* defaults ---
;; Old custom keys now noop and notify the native replacement, to retrain
;; muscle memory. (Definition has no gr* default, so gd stays functional below.)
(local lsp-nudges {:<leader>ca "gra  (code action)"
                   :gD "grt  (go to definition)"
                   :gR "grr  (references)"})

(each [lhs target (pairs lsp-nudges)]
  (vim.keymap.set :n lhs
                  (fn []
                    (vim.notify (.. "Deprecated keymap — use " target)
                                vim.log.levels.WARN {:title "LSP keymap moved"}))
                  {:desc (.. "moved -> " target) :silent true}))

;; grt natively does type_definition; remap it to go-to-definition instead,
;; which is template-aware in Vue (jumps to component files). No bare custom gd.
;; grt jumps straight to the first result; grT keeps the full quickfix list.
(fn goto-definition-first []
  (vim.lsp.buf.definition {:on_list (fn [o]
                                      (let [it (. o.items 1)]
                                        (when it
                                          (vim.fn.setqflist {} " "
                                                            {:title o.title
                                                             :items [it]})
                                          (vim.cmd :cfirst))))}))

(vim.keymap.set :n :grt goto-definition-first
                {:desc "Go to definition (first)"})

(vim.keymap.set :n :grT vim.lsp.buf.definition
                {:desc "Go to definition (list)"})

(vim.keymap.set :n :grs
                (fn []
                  (if (= vim.bo.filetype :vue)
                      ((. (require :lsp.vue-symbols) :pick) :bottom)
                      ((. (require :snacks) :picker :lsp_symbols) {:layout :bottom})))
                {:desc :Symbols})
