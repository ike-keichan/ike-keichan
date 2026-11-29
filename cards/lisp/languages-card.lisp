;;; 使っている言語のカード。

(setq *languages-card-width* *card-width*)
(setq *languages-bar-x* 20)
(setq *languages-bar-y* 48)
(setq *languages-bar-height* 8)
(setq *languages-bar-width* (- *languages-card-width* (* *languages-bar-x* 2)))
(setq *languages-legend-y* 84)
(setq *languages-legend-row-height* 24)
(setq *languages-legend-column-width* (/ *languages-bar-width* 2))

;; 名前が names に入っているものを、items から除く。大文字と小文字は、区別しない。
(defun remove-named (items names)
  (let ((lowered (mapcar (lambda (name) (string-downcase name)) names)))
    (remove-if (lambda (item) (member (string-downcase (getf item :name)) lowered)) items)))

;; 言語のリスト totals に、language の量を足す。同じ名前の言語がなければ、末尾に加える。
(defun add-language (totals language)
  (cond ((null totals) (list language))
        ((equal (getf (car totals) :name) (getf language :name))
         (cons (list :name (getf language :name)
                     :color (getf language :color)
                     :size (+ (getf (car totals) :size) (getf language :size)))
               (cdr totals)))
        (t (cons (car totals) (add-language (cdr totals) language)))))

;; リポジトリごとの言語の量を、言語ごとに足し合わせて、量の多い順に並べる。
(defun sum-languages (repositories)
  (sort (reduce (lambda (totals repository)
                  (reduce (lambda (inner language) (add-language inner language))
                          (getf repository :languages)
                          totals))
                repositories
                nil)
        (lambda (first second) (> (getf first :size) (getf second :size)))))

;; リストの先頭から、多くても count 個を取り出す。
(defun take (items count)
  (if (or (null items) (= count 0))
      nil
      (cons (car items) (take (cdr items) (- count 1)))))

;; 載せない言語を除き、量の多い順に count 個を取り出して、割合（:percentage）を付ける。
;; 割合は、取り出した言語の合計を 100% とする。
(defun select-languages (languages hidden count)
  (let* ((selected (take (remove-named languages hidden) count))
         (total (reduce (lambda (sum language) (+ sum (getf language :size))) selected 0)))
    (mapcar (lambda (language)
              (list :name (getf language :name)
                    :color (getf language :color)
                    :percentage (if (= total 0) 0.0 (/ (* 100.0 (getf language :size)) total))))
            selected)))

;; アカウントの数字から、カードに載せる言語のリストを作る。
(defun profile-languages (profile)
  (select-languages
   (sum-languages (remove-named (getf profile :repositories) *language-excluded-repositories*))
   *hidden-languages*
   *language-count*))

;; 割合を表す帯の、言語ごとの区切りを、左から順に並べた要素のリストにする。
(defun languages-bar-segments (languages x)
  (if (null languages)
      nil
      (let ((width (/ (* *languages-bar-width* (getf (car languages) :percentage)) 100.0)))
        (cons `(rect (:x ,(* 1.0 x) :y ,*languages-bar-y*
                      :width ,width :height ,*languages-bar-height*
                      :fill ,(getf (car languages) :color))
                     ,@(animation "width" 0 width 0.8 0))
              (languages-bar-segments (cdr languages) (+ x width))))))

;; 割合を表す帯の要素を返す。両端を丸くするために、切り抜きの枠を使う。
(defun languages-bar (languages theme)
  (let ((clip-id (concatenate "bar-" (getf theme :name))))
    `((clipPath (:id ,clip-id)
        (rect (:x ,*languages-bar-x* :y ,*languages-bar-y*
               :width ,*languages-bar-width* :height ,*languages-bar-height* :rx 4)))
      (rect (:x ,*languages-bar-x* :y ,*languages-bar-y*
             :width ,*languages-bar-width* :height ,*languages-bar-height* :rx 4
             :fill ,(getf theme :track)))
      (g (:clip-path ,(concatenate "url(#" clip-id ")"))
         ,@(languages-bar-segments languages *languages-bar-x*)))))

;; 凡例の1つ分（色の印、言語の名前、割合）の要素を返す。index は、何番目かを表す。
(defun languages-legend-item (language theme index)
  (let ((x (+ *languages-bar-x* (* (mod index 2) *languages-legend-column-width*)))
        (y (+ *languages-legend-y* (* (floor (/ index 2)) *languages-legend-row-height*))))
    `(g ()
        (circle (:cx ,(+ x 5) :cy ,(- y 4) :r 5 :fill ,(getf language :color)))
        (text (:x ,(+ x 18) :y ,y :font-size 12 :fill ,(getf theme :label))
              ,(concatenate (getf language :name) " ")
              (tspan (:fill ,(getf theme :value) :font-weight 600)
                     ,(concatenate (format-fixed (getf language :percentage) 1) "%"))))))

;; 凡例を、2列に並べた要素のリストにする。
(defun languages-legend (languages theme index)
  (if (null languages)
      nil
      (cons (languages-legend-item (car languages) theme index)
            (languages-legend (cdr languages) theme (+ index 1)))))

;; 使っている言語のカードの要素を返す。
(defun languages-card (languages theme)
  (card theme
        *languages-card-width*
        "Most Used Languages"
        (append (languages-bar languages theme)
                (languages-legend languages theme 0))))

;; 使っている言語のカードを、SVG の文字で返す。
(defun render-languages-card (languages theme)
  (render-svg (languages-card languages theme)))
