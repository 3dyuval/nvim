;; MetaView v1 — render projects from ~/learn/.meta as a mochi list,
;; fullscreen (dashboard-style, not a float). See ./README.md for the PRD.

(local M {})
(local m (require :mochi))
(local source (require :workspace.meta.source))
(local dispatch (require :workspace.meta.dispatch))

(var config {:root source.default_root})

(fn item-prefix [p]
  (if p.present " " " "))

(fn Row [p on-select]
  (let [hovered (m.signal false)]
    (m.button
      {:width :full
       :on_press (fn [] (on-select p))
       :on_hover hovered
       :style (fn [] (if (hovered) :MochiSelected nil))
       1 (m.flex
           {:padding_left 1
            :padding_right 1
            1 (m.inline
                {1 (fn [] (if (hovered) "▎" " "))
                 :style (fn [] (if (hovered) :MochiSelectedBar nil))})
            2 (m.block {1 (.. (item-prefix p) p.name)
                        :grow 1 :basis 0})
            3 (m.inline
                (fn [] (if (hovered) "› open " ""))
                :MochiMuted)})})))

(fn open []
  (let [root (or (source.find_root) config.root)
        projects (source.load root)]
    (if (= 0 (length projects))
        (vim.notify (.. "metaview: no projects in " root "/.meta")
                    vim.log.levels.WARN)
        (let [win (_G.Mochi.window
                    {:position :float
                     :width 0
                     :height 0
                     :border :none
                     :minimal true
                     :enter true
                     :backdrop false})
              view (_G.Mochi.view win {:hide_cursor true :snap true})
              on-select (fn [p]
                          (view:destroy)
                          (win:close)
                          (dispatch.run p.name))
              column [(m.block {1 "Repos"
                                :style :MochiTitle
                                :padding_bottom 1})]]
          (each [_ p (ipairs projects)]
            (table.insert column (Row p on-select)))
          (win:on :WinClosed (fn [] (view:destroy)) {:win true})
          (win:map :n :q
                   (fn [] (view:destroy) (win:close))
                   {:desc "close"})
          (win:map :n :r
                   (fn [] (view:destroy) (win:close) (open))
                   {:desc "reload"})
          (view:render
            (m.flex
              {:direction :column
               :justify :center
               :align :center
               :height (fn [] (view:rows))
               1 (m.block
                   {:width (fn [] (math.min 72 (- (view:columns) 4)))
                    1 column})}))))))

(fn setup [opts]
  (when opts
    (each [k v (pairs opts)] (tset config k v))))

(fn reload [] (open))

(set M.setup setup)
(set M.open open)
(set M.reload reload)

M
