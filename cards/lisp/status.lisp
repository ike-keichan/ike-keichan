;;; status の欄に置く、カードをまとめた画像。
;;;
;;; カードを1つの画像の中に並べるので、カードどうしのすきまと、端の位置が、ぴったりそろう。
;;;
;;;   [言語]        [統計]
;;;   [月ごとの活動] [連続記録]
;;;   [草（カード2つ分の幅）    ]

;; svg の要素を、位置 (x, y) に置く。要素の属性に、:x と :y を足す。
(defun place (node x y)
  (cons (car node)
        (cons (append (list :x x :y y) (car (cdr node)))
              (cdr (cdr node)))))

;; 上から row 段目（0 から数える）の、上端の位置を返す。
(defun status-row-y (row)
  (* row (+ *card-height* *card-gap*)))

;; 右の列の、左端の位置を返す。
(defun status-right-x ()
  (+ *card-width* *card-gap*))

;; カードをまとめた画像の要素を返す。languages は、言語のカードに載せる言語のリストである。
(defun status-board (profile languages theme)
  (let ((width *wide-card-width*)
        (height (- (status-row-y 3) *card-gap*)))
    `(svg (:xmlns "http://www.w3.org/2000/svg"
           :width ,width :height ,height
           :viewBox ,(concatenate "0 0 " (to-string width) " " (to-string height))
           :role "img" :aria-label "Status")
       (title () "Status")
       ,(place (languages-card languages theme) 0 (status-row-y 0))
       ,(place (stats-card profile theme) (status-right-x) (status-row-y 0))
       ,(place (monthly-card profile theme) 0 (status-row-y 1))
       ,(place (streak-card profile theme) (status-right-x) (status-row-y 1))
       ,(place (grass-card profile theme) 0 (status-row-y 2)))))

;; カードをまとめた画像を、SVG の文字で返す。
(defun render-status-board (profile languages theme)
  (render-svg (status-board profile languages theme)))
