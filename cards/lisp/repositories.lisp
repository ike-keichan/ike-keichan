;;; リポジトリを見せるカード（リポジトリのカード、最近の活動）。
;;;
;;; 画像に出すのは、公開のリポジトリだけである。

;;; ---------------------------------------------------------------------------
;;; 文字の折り返し

;; 幅の狭い文字（半角の英数字と記号）のリスト。
(setq *narrow-characters*
      (let ((characters " !\"#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\\]^_`abcdefghijklmnopqrstuvwxyz{|}~"))
        (do ((index 0 (+ index 1))
             (result nil (cons (subseq characters index (+ index 1)) result)))
            ((= index (length characters)) result))))

;; 1文字の幅を、全角の文字を 1 として返す。
(defun character-width (character)
  (if (member character *narrow-characters*) 0.52 1.0))

;; 文字の幅を、全角の文字を 1 として返す。
(defun text-width (text)
  (do ((index 0 (+ index 1))
       (width 0.0 (+ width (character-width (subseq text index (+ index 1))))))
      ((= index (length text)) width)))

;; 途中で折り返さない、ひとかたまりの文字かどうかを返す。半角の英数字と記号（空白を除く）が、これに当たる。
(defun word-character-p (character)
  (and (member character *narrow-characters*) (not (equal character " "))))

;; 文字を、折り返してよい位置で区切った、かたまりのリストにする。
;; 半角の英数字と記号の並びは、1つのかたまりにする。それ以外は、1文字で1つのかたまりにする。
;; 状態は (できたかたまりのリスト（新しい順） 作りかけの英数字のかたまり) の形である。
(defun split-words (text)
  (let ((state (do ((index 0 (+ index 1))
                    (state (list nil "")
                           (let ((character (subseq text index (+ index 1)))
                                 (word (car (cdr state))))
                             (cond ((word-character-p character)
                                    (list (car state) (concatenate word character)))
                                   ((equal word "")
                                    (list (cons character (car state)) ""))
                                   (t (list (cons character (cons word (car state))) ""))))))
                   ((= index (length text)) state))))
    (reverse-list (if (equal (car (cdr state)) "")
                      (car state)
                      (cons (car (cdr state)) (car state))))))

;; 行の先頭に置かない文字（閉じるかっこ、句読点）のリスト。
(setq *no-line-start-characters* (list "、" "。" "）" "」" "," "." ")"))

;; 文字を、幅 max-width（全角の文字の数）で折り返して、行のリストにする。
;; 英数字のかたまりの途中では折り返さない。句読点と閉じるかっこは、行の先頭に置かない。
;; 状態は (できた行のリスト（新しい順） いまの行 いまの行の幅) の形である。
(defun wrap-text (text max-width)
  (let ((state (reduce (lambda (state word)
                         (let ((line (car (cdr state)))
                               (line-width (car (cdr (cdr state))))
                               (width (text-width word)))
                           (cond ((or (<= (+ line-width width) max-width)
                                      (equal line "")
                                      (member word *no-line-start-characters*))
                                  (list (car state) (concatenate line word) (+ line-width width)))
                                 ((equal word " ")
                                  (list (cons line (car state)) "" 0.0))
                                 (t (list (cons line (car state)) word width)))))
                       (split-words text)
                       (list nil "" 0.0))))
    (reverse-list (if (equal (car (cdr state)) "")
                      (car state)
                      (cons (car (cdr state)) (car state))))))

;; 行のリストを、多くても max-lines 行にする。入りきらないときは、最後の行の末尾を「…」にする。
(defun clamp-lines (lines max-lines)
  (if (> (length lines) max-lines)
      (let* ((kept (subseq lines 0 max-lines))
             (last-line (elt kept (- max-lines 1))))
        (append (subseq kept 0 (- max-lines 1))
                (list (concatenate (subseq last-line 0 (- (length last-line) 1)) "…"))))
      lines))

;;; ---------------------------------------------------------------------------
;;; リポジトリの絞り込み

;; 公開のリポジトリだけを返す。
(defun public-repositories (repositories)
  (remove-if (lambda (repository) (not (equal (getf repository :visibility) "public"))) repositories))

;; 名前が name の、公開のリポジトリを返す。なければ、エラーにする。
(defun find-public-repository (repositories name)
  (let ((found (remove-if (lambda (repository) (not (equal (getf repository :name) name)))
                          (public-repositories repositories))))
    (if (null found)
        (error "公開のリポジトリが見つからない: ~a" name)
        (car found))))

;;; ---------------------------------------------------------------------------
;;; リポジトリのカード

(setq *repository-card-height* 120)

;; 画像の下に付ける余白。README で縦に並べたときの、すきまになる。
(setq *repository-image-bottom* 8)

;; 言語の印と名前、スターの数を、1行に並べた要素のリストを返す。
(defun repository-footer (repository theme width)
  (append
   (if (equal (getf repository :language) "")
       nil
       `((circle (:cx 25 :cy ,(- *repository-card-height* 22) :r 5 :fill ,(getf repository :language-color)))
         (text (:x 36 :y ,(- *repository-card-height* 18) :font-size 12 :fill ,(getf theme :label))
               ,(getf repository :language))))
   `((text (:x ,(- width 20) :y ,(- *repository-card-height* 18) :font-size 12 :text-anchor "end"
            :fill ,(getf theme :label))
           ,(concatenate "★ " (format-number (getf repository :stars)))))))

;; 説明の行を、上から順に並べた要素のリストにする。
(defun repository-description (lines theme)
  (map-indexed
   (lambda (index line)
     `(text (:x 20 :y ,(+ 54 (* index 18)) :font-size 12 :fill ,(getf theme :label)) ,line))
   lines))

;; リポジトリのカード（幅 width）の要素を返す。
(defun repository-card (repository theme width)
  `(svg (:width ,width :height ,*repository-card-height*
         :viewBox ,(concatenate "0 0 " (to-string width) " " (to-string *repository-card-height*)))
     (rect (:x 0.5 :y 0.5 :width ,(- width 1) :height ,(- *repository-card-height* 1) :rx 6
            :fill ,(getf theme :background) :stroke ,(getf theme :border)))
     (g (:font-family ,*card-font-family*)
        (text (:x 20 :y 30 :font-size 15 :font-weight 600 :fill ,(getf theme :title))
              ,(getf repository :name))
        ,@(repository-description
           (clamp-lines (wrap-text (getf repository :description) (/ (- width 40) 12.0)) 2)
           theme)
        ,@(repository-footer repository theme width))))

;; README に置く、リポジトリのカードの画像の要素を返す。
;;
;; layout は、置き方を表す。:wide は、カード2つ分の幅の1枚。:half は、カード1つ分の幅の1枚で、
;; 左右に *card-gap* の半分ずつの余白を付ける。2枚を横にすきまなく並べると、あいだが *card-gap* になり、
;; カードの両端は :wide の1枚と揃う。狭い画面で縦に並んでも、余白が左右で同じなので、ずれない。
(defun repository-image (repository theme layout)
  (let* ((margin (if (eq layout :wide) 0 (/ *card-gap* 2)))
         (width (if (eq layout :wide) *wide-card-width* (+ *card-width* *card-gap*)))
         (card-width (if (eq layout :wide) *wide-card-width* *card-width*))
         (height (+ *repository-card-height* *repository-image-bottom*)))
    `(svg (:xmlns "http://www.w3.org/2000/svg"
           :width ,width :height ,height
           :viewBox ,(concatenate "0 0 " (to-string width) " " (to-string height))
           :role "img" :aria-label ,(getf repository :name))
       (title () ,(getf repository :name))
       ,(place (repository-card repository theme card-width)
               margin
               0))))

;; カード1つ分の幅の、何も描かれていない画像を、SVG の文字で返す。
;;
;; カードの数が奇数のとき、最後の段の右に置く。README は中央にそろえているので、これがないと、
;; 最後の1枚が中央に来る。高さは 1 なので、狭い画面で縦に並んでも、すきまにならない。
(defun render-spacer ()
  (let ((width (+ *card-width* *card-gap*)))
    (render-svg
     `(svg (:xmlns "http://www.w3.org/2000/svg"
            :width ,width :height 1
            :viewBox ,(concatenate "0 0 " (to-string width) " 1")
            :aria-hidden "true")
        (rect (:width ,width :height 1 :fill "none"))))))

;; README に置くリポジトリ1つ分の、ファイル（名前と中身）を返す。
;; entry は (リポジトリの名前 置き方) の形である。
(defun repository-file (repositories theme entry)
  (list (concatenate "repo-" (car entry) "-" (getf theme :name) ".svg")
        (render-svg (repository-image (find-public-repository repositories (car entry))
                                      theme
                                      (car (cdr entry))))))

;;; ---------------------------------------------------------------------------
;;; 最近の活動

;; 名前が names に入っていない、公開のリポジトリを、最後に更新した日の新しい順に、多くても count 個返す。
;; repositories は、最後に更新した日の新しい順に並んでいるものとする。
(defun recent-repositories (repositories excluded count)
  (take (remove-named (public-repositories repositories) excluded) count))

;; 最近の活動の1行分（言語の印、リポジトリの名前、言語、更新した日）の要素を返す。
(defun recent-row (repository theme y)
  `(g ()
      (circle (:cx 25 :cy ,(- y 4) :r 5 :fill ,(getf repository :language-color)))
      (text (:x 38 :y ,y :font-size 13 :font-weight 600 :fill ,(getf theme :value))
            ,(getf repository :name))
      (text (:x ,(/ *wide-card-width* 2) :y ,y :font-size 12 :fill ,(getf theme :label))
            ,(getf repository :language))
      (text (:x ,(- *wide-card-width* 20) :y ,y :font-size 12 :text-anchor "end" :fill ,(getf theme :label))
            ,(getf repository :pushed-on))))

;; 最近の活動のカードの要素を返す。
(defun recent-card (profile theme)
  (card theme
        *wide-card-width*
        "Recently Updated"
        (map-indexed
         (lambda (index repository) (recent-row repository theme (+ 62 (* index 22))))
         (recent-repositories (getf profile :repositories) *recent-excluded-repositories* *recent-count*))))

;; 最近の活動のカードを、SVG の文字で返す。
(defun render-recent-card (profile theme)
  (render-svg (recent-card profile theme)))
