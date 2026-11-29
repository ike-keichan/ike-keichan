;;; トロフィー。
;;;
;;; 項目ごとに数を数えて、数に応じたランクを付ける。
;;; ランクの境目の数は、github-profile-trophy（https://github.com/ryo-ma/github-profile-trophy）
;;; のものに合わせている。Languages の境目だけは、独自に決めた。

;; ランクの名前。上位から順に並べる。
(setq *trophy-ranks* (list "SSS" "SS" "S" "AAA" "AA" "A" "B" "C"))

;; ランクの境目の数。*trophy-ranks* と同じ順に並べる。
(setq *trophy-thresholds*
      (list :commits (list 4000 2000 1000 500 200 100 10 1)
            :pull-requests (list 1000 500 200 100 50 20 10 1)
            :issues (list 1000 500 200 100 50 20 10 1)
            :repositories (list 50 45 40 35 30 20 10 1)
            :stars (list 2000 700 200 100 50 30 10 1)
            :followers (list 1000 400 200 100 50 20 10 1)
            :languages (list 30 25 20 15 10 7 4 1)
            ;; アカウントを作ってからの月数。20年、15年、10年、7年半、5年、3年、1年半、半年。
            :experience (list 240 180 120 90 60 36 18 6)))

(setq *trophy-columns* 4)
;; トロフィー2つと、すきま1つで、カード1つ分の幅になる。
(setq *trophy-gap* *card-gap*)
(setq *trophy-width* (/ (- *card-width* *trophy-gap*) 2))
(setq *trophy-height* 130)

;; 月数を、年数の文字にする。 (format-years 101) => "8 years"
(defun format-years (months)
  (let ((years (floor (/ months 12))))
    (concatenate (to-string years) (if (= years 1) " year" " years"))))

;; アカウントの数字から、トロフィーのリストを作る。
;; 1つのトロフィーは (:title 名前 :value 数 :label 表示する文字 :thresholds 境目の数) の形である。
(defun trophies (profile)
  (let* ((repositories (getf profile :repositories))
         (languages (length (sum-languages (remove-named repositories *language-excluded-repositories*)))))
    (list (list :title "Commits" :value (getf profile :commits)
                :label (format-number (getf profile :commits))
                :thresholds (getf *trophy-thresholds* :commits))
          (list :title "Pull Requests" :value (getf profile :pull-requests)
                :label (format-number (getf profile :pull-requests))
                :thresholds (getf *trophy-thresholds* :pull-requests))
          (list :title "Issues" :value (getf profile :issues)
                :label (format-number (getf profile :issues))
                :thresholds (getf *trophy-thresholds* :issues))
          (list :title "Repositories" :value (length repositories)
                :label (format-number (length repositories))
                :thresholds (getf *trophy-thresholds* :repositories))
          (list :title "Stars" :value (total-stars repositories)
                :label (format-number (total-stars repositories))
                :thresholds (getf *trophy-thresholds* :stars))
          (list :title "Followers" :value (getf profile :followers)
                :label (format-number (getf profile :followers))
                :thresholds (getf *trophy-thresholds* :followers))
          (list :title "Languages" :value languages
                :label (format-number languages)
                :thresholds (getf *trophy-thresholds* :languages))
          (list :title "Experience" :value (getf profile :account-months)
                :label (format-years (getf profile :account-months))
                :thresholds (getf *trophy-thresholds* :experience)))))

;; 数が届いている、いちばん上のランクの位置（0 が最上位）を返す。どのランクにも届いていなければ nil を返す。
(defun trophy-rank-index (value thresholds index)
  (cond ((null thresholds) nil)
        ((>= value (car thresholds)) index)
        (t (trophy-rank-index value (cdr thresholds) (+ index 1)))))

;; ランクの位置から、ランクの名前を返す。ランクがなければ "-" を返す。
(defun trophy-rank-name (rank-index)
  (if (null rank-index) "-" (elt *trophy-ranks* rank-index)))

;; 次のランクまでの進み具合を、0 以上 1 以下の数で返す。最上位のときは 1 を返す。
(defun trophy-progress (value thresholds rank-index)
  (cond ((null rank-index)
         (/ (* 1.0 value) (elt thresholds (- (length thresholds) 1))))
        ((= rank-index 0) 1.0)
        (t (let ((current (elt thresholds rank-index))
                 (next (elt thresholds (- rank-index 1))))
             (/ (* 1.0 (- value current)) (- next current))))))

;; ランクの位置から、トロフィーの色を返す。S 以上は金、A 以上は銀、C 以上は銅である。
(defun trophy-color (theme rank-index)
  (cond ((null rank-index) (getf theme :unranked))
        ((< rank-index 3) (getf theme :gold))
        ((< rank-index 6) (getf theme :silver))
        (t (getf theme :bronze))))

;; トロフィーの絵（幅 48、高さ 44）を、色を付けた要素のリストで返す。
;; 杯、左右の持ち手、脚、台を、図形を組み合わせて描く。
(defun trophy-icon (color)
  `((path (:d "M12 4 H36 V16 A12 12 0 0 1 12 16 Z" :fill ,color))
    (path (:d "M12 8 C3 8 3 19 12 19" :fill "none" :stroke ,color :stroke-width 3))
    (path (:d "M36 8 C45 8 45 19 36 19" :fill "none" :stroke ,color :stroke-width 3))
    (rect (:x 22 :y 28 :width 4 :height 8 :fill ,color))
    (rect (:x 14 :y 36 :width 20 :height 6 :rx 2 :fill ,color))))

;; トロフィー1つ分（枠、名前、絵、ランク、数、進み具合の帯）の要素を返す。x と y は、左上の位置である。
(defun trophy-tile (trophy theme x y)
  (let* ((value (getf trophy :value))
         (thresholds (getf trophy :thresholds))
         (rank-index (trophy-rank-index value thresholds 0))
         (color (trophy-color theme rank-index))
         (center (/ *trophy-width* 2.0))
         (bar-width (- *trophy-width* 40)))
    `(g (:transform ,(concatenate "translate(" (to-string x) " " (to-string y) ")"))
        (rect (:x 0.5 :y 0.5 :width ,(- *trophy-width* 1) :height ,(- *trophy-height* 1) :rx 6
               :fill ,(getf theme :background) :stroke ,(getf theme :border)))
        (text (:x ,center :y 22 :font-size 12 :text-anchor "middle" :fill ,(getf theme :label))
              ,(getf trophy :title))
        (g (:transform ,(concatenate "translate(" (format-fixed (- center 24) 2) " 30)"))
           ,@(trophy-icon color)
           (text (:x 24 :y 18
                  :font-size ,(if (< (length (trophy-rank-name rank-index)) 3) 10 8)
                  :font-weight 700 :text-anchor "middle"
                  :fill ,(getf theme :background))
                 ,(trophy-rank-name rank-index)))
        (text (:x ,center :y 98 :font-size 14 :font-weight 600 :text-anchor "middle"
               :fill ,(getf theme :value))
              ,(getf trophy :label))
        (rect (:x 20 :y 110 :width ,bar-width :height 4 :rx 2 :fill ,(getf theme :track)))
        (rect (:x 20 :y 110
               :width ,(* bar-width (trophy-progress value thresholds rank-index))
               :height 4 :rx 2 :fill ,color)
              ,@(animation "width" 0 (* bar-width (trophy-progress value thresholds rank-index)) 0.8 0)))))

;; トロフィーのリストを、左上から *trophy-columns* 列に並べた要素のリストにする。
(defun trophy-tiles (trophies theme index)
  (if (null trophies)
      nil
      (cons (trophy-tile (car trophies)
                         theme
                         (* (mod index *trophy-columns*) (+ *trophy-width* *trophy-gap*))
                         (* (floor (/ index *trophy-columns*)) (+ *trophy-height* *trophy-gap*)))
            (trophy-tiles (cdr trophies) theme (+ index 1)))))

;; count 個のトロフィーを並べるのに必要な行の数を返す。
(defun trophy-row-count (count)
  (floor (/ (+ count (- *trophy-columns* 1)) *trophy-columns*)))

;; トロフィーを並べた画像を、SVG の文字で返す。
(defun render-trophies (profile theme)
  (let* ((items (trophies profile))
         (rows (trophy-row-count (length items)))
         (width (- (* *trophy-columns* (+ *trophy-width* *trophy-gap*)) *trophy-gap*))
         (height (- (* rows (+ *trophy-height* *trophy-gap*)) *trophy-gap*)))
    (render-svg
     `(svg (:xmlns "http://www.w3.org/2000/svg"
            :width ,width :height ,height
            :viewBox ,(concatenate "0 0 " (to-string width) " " (to-string height))
            :role "img" :aria-label "Trophies")
        (title () "Trophies")
        (g (:font-family ,*card-font-family*)
           ,@(trophy-tiles items theme 0))))))
