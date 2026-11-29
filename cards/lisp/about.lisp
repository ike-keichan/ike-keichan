;;; Lisp の書き方をした、自己紹介のカード。

;; 自己紹介の文。Lisp のプログラムの書き方で、1行ずつ書く。
(setq *about-lines*
      (list "(defun introduce (name)"
            "  (list name"
            "        (role \"maybe software engineer\")"
            "        (location 'japan :dual-life (cons 'osaka 'tokyo))"
            "        (loves 'tech-communities"
            "               (mapcar #'as '(attendee staff speaker)))"
            "        (member-of '(\"TSKaigi\""
            "                     \"React Tokyo\""
            "                     \"Frontend Conference Kansai\""
            "                     etc))))"
            ""
            "(introduce \"Keisuke Ikeda\")"))

(setq *about-line-height* 22)
(setq *about-first-line-y* 62)

;; 自己紹介のカードの要素を返す。行の数に合わせて、高さを決める。
(defun about-card (theme)
  (let ((width *wide-card-width*)
        (height (+ *about-first-line-y* (* (- (length *about-lines*) 1) *about-line-height*) 24)))
    `(svg (:xmlns "http://www.w3.org/2000/svg"
           :width ,width :height ,height
           :viewBox ,(concatenate "0 0 " (to-string width) " " (to-string height))
           :role "img" :aria-label "About me")
       (title () "About me")
       (rect (:x 0.5 :y 0.5 :width ,(- width 1) :height ,(- height 1) :rx 6
              :fill ,(getf theme :background) :stroke ,(getf theme :border)))
       (text (:x 20 :y 32 :font-size 16 :font-weight 600 :font-family ,*card-font-family*
              :fill ,(getf theme :title))
             "About me")
       ,@(map-indexed
          (lambda (index line)
            `(text (:x 20 :y ,(+ *about-first-line-y* (* index *about-line-height*))
                    :font-size 13 :font-family ,*code-font-family* :xml:space "preserve")
                   ,@(code-spans line theme)))
          *about-lines*))))

;; 自己紹介のカードを、SVG の文字で返す。
(defun render-about-card (theme)
  (render-svg (about-card theme)))
