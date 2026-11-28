;;; カードの配色。

;; 暗い画面用の配色（Tokyo Night）。
(setq *dark-theme*
      (list :name "dark"
            :background "#1a1b27"
            :border "#2f334d"
            :title "#70a5fd"
            :label "#a9b1d6"
            :value "#38bdae"
            :track "#2f334d"))

;; 明るい画面用の配色。
(setq *light-theme*
      (list :name "light"
            :background "#ffffff"
            :border "#d0d7de"
            :title "#0969da"
            :label "#57606a"
            :value "#1f2328"
            :track "#eaeef2"))

(setq *themes* (list *dark-theme* *light-theme*))
