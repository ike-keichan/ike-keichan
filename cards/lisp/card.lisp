;;; カードに共通する、枠と題。

;; カードを並べるときの、すきま。
(setq *card-gap* 12)

;; カードの幅。トロフィー2つ分（トロフィーの幅 151 が2つと、すきま1つ）にそろえる。
(setq *card-width* 314)

;; 幅の広いカードの幅。カード2つ分（トロフィー4つ分）にそろえる。
(setq *wide-card-width* (+ (* *card-width* 2) *card-gap*))

;; カードの高さ。並べたときにそろうように、すべてのカードで同じにする。
(setq *card-height* 170)

(setq *card-font-family* "'Segoe UI', 'Helvetica Neue', Arial, sans-serif")

;; カードの枠と題を描き、中身（要素のリスト）を入れた、svg の要素を返す。
(defun card (theme width title body)
  `(svg (:xmlns "http://www.w3.org/2000/svg"
         :width ,width
         :height ,*card-height*
         :viewBox ,(concatenate "0 0 " (to-string width) " " (to-string *card-height*))
         :role "img"
         :aria-label ,title)
     (title () ,title)
     (rect (:x 0.5 :y 0.5
            :width ,(- width 1) :height ,(- *card-height* 1)
            :rx 6
            :fill ,(getf theme :background)
            :stroke ,(getf theme :border)))
     (g (:font-family ,*card-font-family*)
        (text (:x 20 :y 32 :font-size 16 :font-weight 600 :fill ,(getf theme :title)) ,title)
        ,@body)))
