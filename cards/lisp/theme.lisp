;;; カードの配色。

;; 暗い画面用の配色（Tokyo Night）。
(setq *dark-theme*
      (list :name "dark"
            :background "#1a1b27"
            :border "#2f334d"
            :title "#70a5fd"
            :label "#a9b1d6"
            :value "#38bdae"
            :accent "#38bdae"
            :track "#2f334d"
            :gold "#e0af68"
            :silver "#a9b1d6"
            :bronze "#c8794a"
            :unranked "#565f89"
            :grass (list "#2a2e42" "#1f4d47" "#27766b" "#2f9e8f" "#38bdae")))

;; 明るい画面用の配色。
(setq *light-theme*
      (list :name "light"
            :background "#ffffff"
            :border "#d0d7de"
            :title "#0969da"
            :label "#57606a"
            :value "#1f2328"
            :accent "#1a7f37"
            :track "#eaeef2"
            :gold "#bf8700"
            :silver "#6e7781"
            :bronze "#a5562a"
            :unranked "#afb8c1"
            :grass (list "#ebedf0" "#9be9a8" "#40c463" "#30a14e" "#216e39")))

(setq *themes* (list *dark-theme* *light-theme*))
