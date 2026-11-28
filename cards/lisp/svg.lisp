;;; リストで書いた SVG を、文字にする。
;;;
;;; 要素は (名前 属性 子 ...) の形のリストで書く。
;;; 属性は (:名前 値 ...) の形のリストで、ないときは () と書く。
;;; 子は、要素か、文字か、数である。
;;;
;;;   (render-svg '(text (:x 20 :y 32) "Hello"))
;;;   => "<text x=\"20\" y=\"32\">Hello</text>"

;; 属性の値や、子の文字を、SVG に書ける文字にする。小数は、小数点以下2桁にする。
(defun svg-value (value)
  (cond ((stringp value) (escape-xml value))
        ((floatp value) (format-fixed value 2))
        ((numberp value) (to-string value))
        (t (error "SVG に書けない値: ~a" value))))

;; キーワード（:font-size）を、属性の名前（font-size）にする。
(defun svg-attribute-name (keyword)
  (subseq (to-string keyword) 1))

;; 属性のリストを、文字にする。 (:x 1 :y 2) => " x=\"1\" y=\"2\""
(defun render-svg-attributes (attributes)
  (if (null attributes)
      ""
      (concatenate " "
                   (svg-attribute-name (car attributes))
                   "=\""
                   (svg-value (car (cdr attributes)))
                   "\""
                   (render-svg-attributes (cdr (cdr attributes))))))

;; 要素か、文字か、数を、文字にする。
(defun render-svg (node)
  (if (consp node)
      (let ((name (to-string (car node)))
            (attributes (render-svg-attributes (car (cdr node))))
            (children (cdr (cdr node))))
        (if (null children)
            (concatenate "<" name attributes "/>")
            (concatenate "<" name attributes ">"
                         (join-strings (mapcar (lambda (child) (render-svg child)) children))
                         "</" name ">")))
      (svg-value node)))
