;;; 活動を見せるカード（草、連続記録、月ごとの活動）。
;;;
;;; 日ごとの活動の数は、数千個になる。深い再帰は、処理系のスタックを使い切るので、
;;; 長いリストは、再帰ではなく reduce と mapcar でたどる。

;;; ---------------------------------------------------------------------------
;;; 共通の関数

;; リストを、逆の順にする。
(defun reverse-list (items)
  (reduce (lambda (reversed item) (cons item reversed)) items nil))

;; リストの各要素に、0 から始まる番号を付けて関数を呼び、nil でない結果を集める。
(defun map-indexed (function items)
  (reverse-list
   (car (cdr (reduce (lambda (state item)
                       (let ((result (apply function (list (car state) item))))
                         (list (+ (car state) 1)
                               (if (null result) (car (cdr state)) (cons result (car (cdr state)))))))
                     items
                     (list 0 nil))))))

;; リストの末尾から、多くても count 個を取り出す。
(defun take-last (items count)
  (if (> (length items) count)
      (subseq items (- (length items) count))
      items))

;;; ---------------------------------------------------------------------------
;;; 連続記録

;; 日ごとの活動の数（古い順）から、活動した日の数を返す。
(defun count-active-days (counts)
  (reduce (lambda (total count) (if (> count 0) (+ total 1) total)) counts 0))

;; 日ごとの活動の数（古い順）をたどって、連続の状態を返す。
;; 状態は (いまの連続日数 最後の日を数える前の連続日数 最長の連続日数) の形である。
(defun scan-streaks (counts)
  (reduce (lambda (state count)
            (let ((run (if (> count 0) (+ (car state) 1) 0)))
              (list run (car state) (max run (car (cdr (cdr state)))))))
          counts
          (list 0 0 0)))

;; 最長の連続日数を返す。
(defun longest-streak (counts)
  (car (cdr (cdr (scan-streaks counts)))))

;; いまの連続日数を返す。
;; 最後の日（今日）にまだ活動がないときは、昨日までの連続日数を返す。
(defun current-streak (counts)
  (let ((state (scan-streaks counts)))
    (if (> (car state) 0) (car state) (car (cdr state)))))

(setq *streak-card-width* *card-width*)

;; 連続記録の1つ分（大きな数と、その下の見出し）の要素を返す。
(defun streak-item (theme x value label)
  `(g ()
      (text (:x ,x :y 100 :font-size 26 :font-weight 600 :text-anchor "middle" :fill ,(getf theme :value))
            ,(format-number value))
      (text (:x ,x :y 126 :font-size 11 :text-anchor "middle" :fill ,(getf theme :label))
            ,label)))

;; 連続記録のカードの要素を返す。
(defun streak-card (profile theme)
  (let ((counts (getf profile :daily-counts)))
    (card theme
          *streak-card-width*
          "Streaks"
          (list (streak-item theme (* *streak-card-width* (/ 1 6.0)) (count-active-days counts) "Active days")
                (streak-item theme (* *streak-card-width* (/ 3 6.0)) (current-streak counts) "Current streak")
                (streak-item theme (* *streak-card-width* (/ 5 6.0)) (longest-streak counts) "Longest streak")))))

;; 連続記録のカードを、SVG の文字で返す。
(defun render-streak-card (profile theme)
  (render-svg (streak-card profile theme)))

;;; ---------------------------------------------------------------------------
;;; 草（直近の活動を、週ごとの列に並べたマス目）

(setq *grass-card-width* *wide-card-width*)
(setq *grass-cell-size* 9)
(setq *grass-cell-step* 11)
(setq *grass-top* 62)

;; 月の番号（1〜12）から、月の名前を返す。
(setq *month-names* (list "Jan" "Feb" "Mar" "Apr" "May" "Jun" "Jul" "Aug" "Sep" "Oct" "Nov" "Dec"))

(defun month-name (number)
  (elt *month-names* (- number 1)))

;; 日付（"2026-11-28"）から、月の番号を返す。
(defun date-month (date)
  (read-from-string (subseq date 5 7)))

;; 日付から、日の番号を返す。
(defun date-day (date)
  (read-from-string (subseq date 8 10)))

;; 活動の数から、色の段階（0〜4）を返す。
(defun grass-level (count)
  (cond ((= count 0) 0)
        ((< count 3) 1)
        ((< count 6) 2)
        ((< count 10) 3)
        (t 4)))

;; マス目の左端の位置を返す。マス目が、カードの中央に来るようにする。
(defun grass-left (calendar)
  (let ((columns (floor (/ (+ (length calendar) 6) 7))))
    (/ (- *grass-card-width* (- (* columns *grass-cell-step*) (- *grass-cell-step* *grass-cell-size*))) 2.0)))

;; マス目の要素のリストを返す。calendar は、日曜から始まる、日ごとのリストである。
(defun grass-cells (calendar theme left)
  (map-indexed
   (lambda (index day)
     `(rect (:x ,(+ left (* (floor (/ index 7)) *grass-cell-step*))
             :y ,(+ *grass-top* (* (mod index 7) *grass-cell-step*))
             :width ,*grass-cell-size* :height ,*grass-cell-size* :rx 2
             :fill ,(elt (getf theme :grass) (grass-level (getf day :count)))
             ,@(hidden-until-animated))
            ,@(animation "opacity" 0 1 0.3 (* (floor (/ index 7)) 0.02))))
   calendar))

;; 月の名前の見出しの要素のリストを返す。月の最初の週の列の上に、月の名前を置く。
(defun grass-month-labels (calendar theme left)
  (map-indexed
   (lambda (index day)
     (if (and (= (mod index 7) 0) (< (date-day (getf day :date)) 8))
         `(text (:x ,(+ left (* (floor (/ index 7)) *grass-cell-step*))
                 :y ,(- *grass-top* 8) :font-size 10 :fill ,(getf theme :label))
                ,(month-name (date-month (getf day :date))))
         nil))
   calendar))

;; 草のカードの要素を返す。
(defun grass-card (profile theme)
  (let* ((calendar (getf profile :calendar))
         (left (grass-left calendar))
         (total (reduce (lambda (sum day) (+ sum (getf day :count))) calendar 0)))
    (card theme
          *grass-card-width*
          "Contributions"
          ;; kei-lisp の append は、引数を2つしか受け取らないので、重ねて呼ぶ。
          (append
           (list `(text (:x ,(- *grass-card-width* 20) :y 32 :font-size 12 :text-anchor "end"
                         :fill ,(getf theme :label))
                        ,(concatenate (format-number total) " in the last year")))
           (append (grass-month-labels calendar theme left)
                   (grass-cells calendar theme left))))))

;; 草のカードを、SVG の文字で返す。
(defun render-grass-card (profile theme)
  (render-svg (grass-card profile theme)))

;;; ---------------------------------------------------------------------------
;;; 月ごとの活動

(setq *monthly-card-width* *card-width*)
(setq *monthly-month-count* 12)
(setq *monthly-baseline* 132)
(setq *monthly-bar-height* 68)
(setq *monthly-bar-width* 14)

;; 月ごとの合計のリスト months に、day の数を足す。その月がなければ、末尾に加える。
;; 1つの月は (:month "2026-11" :count 数) の形である。
(defun add-day-to-months (months day)
  (let ((month (subseq (getf day :date) 0 7)))
    (cond ((null months) (list (list :month month :count (getf day :count))))
          ((equal (getf (car months) :month) month)
           (cons (list :month month :count (+ (getf (car months) :count) (getf day :count)))
                 (cdr months)))
          (t (cons (car months) (add-day-to-months (cdr months) day))))))

;; 日ごとのリストから、月ごとの合計を、古い順に、多くても count 個返す。
(defun monthly-counts (calendar count)
  (take-last (reduce (lambda (months day) (add-day-to-months months day)) calendar nil) count))

;; 月ごとの棒と、月の名前の要素のリストを返す。
(defun monthly-bars (months theme)
  (let* ((largest (reduce (lambda (largest month) (max largest (getf month :count))) months 1))
         (step (/ (- *monthly-card-width* 40) (* 1.0 (length months)))))
    (map-indexed
     (lambda (index month)
       (let* ((center (+ 20 (* step (+ index 0.5))))
              (height (max 1 (/ (* *monthly-bar-height* (getf month :count)) (* 1.0 largest)))))
         `(g ()
             (rect (:x ,(- center (/ *monthly-bar-width* 2.0)) :y ,(- *monthly-baseline* height)
                    :width ,*monthly-bar-width* :height ,(* 1.0 height) :rx 2
                    :fill ,(getf theme :value))
                   ,@(animation "height" 0 (* 1.0 height) 0.6 (* index 0.05))
                   ,@(animation "y" *monthly-baseline* (- *monthly-baseline* height) 0.6 (* index 0.05)))
             (text (:x ,center :y ,(+ *monthly-baseline* 16) :font-size 9 :text-anchor "middle"
                    :fill ,(getf theme :label))
                   ,(month-name (read-from-string (subseq (getf month :month) 5 7)))))))
     months)))

;; 月ごとの活動のカードの要素を返す。
(defun monthly-card (profile theme)
  (card theme
        *monthly-card-width*
        "Monthly Activity"
        (monthly-bars (monthly-counts (getf profile :calendar) *monthly-month-count*) theme)))

;; 月ごとの活動のカードを、SVG の文字で返す。
(defun render-monthly-card (profile theme)
  (render-svg (monthly-card profile theme)))
