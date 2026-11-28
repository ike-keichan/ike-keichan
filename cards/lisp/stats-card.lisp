;;; 統計のカード。

(setq *stats-card-width* *card-width*)
(setq *stats-first-row-y* 60)
(setq *stats-row-height* 24)

;; リポジトリのスターの数を、合計する。
(defun total-stars (repositories)
  (reduce (lambda (total repository) (+ total (getf repository :stars))) repositories 0))

;; アカウントの数字から、カードに載せる行（見出しと数）のリストを作る。
(defun stats-rows (profile)
  (let ((repositories (getf profile :repositories)))
    (list (list "Stars" (total-stars repositories))
          (list "Commits" (getf profile :commits))
          (list "Pull requests" (getf profile :pull-requests))
          (list "Issues" (getf profile :issues))
          (list "Repositories" (length repositories)))))

;; 1行分（印、見出し、数）の要素を返す。
(defun stats-row (theme row y)
  `(g ()
      (circle (:cx 24 :cy ,(- y 5) :r 3 :fill ,(getf theme :title)))
      (text (:x 36 :y ,y :font-size 14 :fill ,(getf theme :label)) ,(car row))
      (text (:x ,(- *stats-card-width* 20) :y ,y
             :font-size 14 :font-weight 600 :text-anchor "end"
             :fill ,(getf theme :value))
            ,(format-number (car (cdr row))))))

;; 行のリストを、上から順に並べた要素のリストにする。
(defun stats-row-elements (theme rows y)
  (if (null rows)
      nil
      (cons (stats-row theme (car rows) y)
            (stats-row-elements theme (cdr rows) (+ y *stats-row-height*)))))

;; 統計のカードの要素を返す。
(defun stats-card (profile theme)
  (card theme
        *stats-card-width*
        "GitHub Stats"
        (stats-row-elements theme (stats-rows profile) *stats-first-row-y*)))

;; 統計のカードを、SVG の文字で返す。
(defun render-stats-card (profile theme)
  (render-svg (stats-card profile theme)))
