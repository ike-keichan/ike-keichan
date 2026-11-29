;;; Lisp の式を、色を付けて見せるための部品。

;; 式を見せるときの、等幅の書体。
(setq *code-font-family* "'SFMono-Regular', Consolas, 'Liberation Mono', Menlo, monospace")

;; 色を付けた1つ分の要素を、spans の先頭に足す。文字が空なら、何もしない。
(defun push-code-span (spans text color)
  (if (equal text "")
      spans
      (cons `(tspan (:fill ,color) ,text) spans)))

;; 式の1行を、色を付けた要素のリストにする。
;; かっこと引用符と注釈は薄い色、文字列は値の色、キーワード（: で始まる語）は見出しの色、ほかは本文の色にする。
;; 状態は (できた要素のリスト（新しい順） 作りかけの文字 いまの種類) の形である。
;; 種類は、nil（ふつうの文字）、:string（文字列の中）、:keyword（キーワードの中）、:comment（; から行末までの注釈）のどれかである。
(defun code-spans (line theme)
  (let ((state (do ((index 0 (+ index 1))
                    (state (list nil "" nil)
                           (let ((character (subseq line index (+ index 1)))
                                 (spans (car state))
                                 (text (car (cdr state)))
                                 (mode (car (cdr (cdr state)))))
                             (cond ((eq mode :comment)
                                    (list spans (concatenate text character) :comment))
                                   ((and (equal character ";") (not (eq mode :string)))
                                    (list (push-code-span spans text (code-color mode theme)) character :comment))
                                   ((eq mode :string)
                                    (if (equal character "\"")
                                        (list (push-code-span spans (concatenate text character) (getf theme :value))
                                              "" nil)
                                        (list spans (concatenate text character) :string)))
                                   ((equal character "\"")
                                    (list (push-code-span spans text (code-color mode theme)) character :string))
                                   ((or (equal character "(") (equal character ")") (equal character "'"))
                                    (list (push-code-span (push-code-span spans text (code-color mode theme))
                                                          character
                                                          (getf theme :unranked))
                                          "" nil))
                                   ((equal character " ")
                                    (list (push-code-span spans text (code-color mode theme)) " " nil))
                                   ((and (equal character ":") (null mode))
                                    (list (push-code-span spans text (code-color mode theme)) character :keyword))
                                   (t (list spans (concatenate text character) mode))))))
                   ((= index (length line)) state))))
    (reverse-list (push-code-span (car state)
                                  (car (cdr state))
                                  (code-color (car (cdr (cdr state))) theme)))))

;; 種類に応じた色を返す。
(defun code-color (mode theme)
  (cond ((eq mode :keyword) (getf theme :title))
        ((eq mode :comment) (getf theme :unranked))
        (t (getf theme :label))))
