;;; 数や文字を、SVG に書ける文字にする。

;; 値を、表示したときの文字にする。
(defun to-string (value)
  (with-output-to-string () (princ value)))

;; 文字のリストを、つなげる。
(defun join-strings (strings)
  (reduce (lambda (joined string) (concatenate joined string)) strings ""))

;; 文字の左側を fill で埋めて、width 文字にする。
(defun pad-left (text width fill)
  (if (< (length text) width)
      (pad-left (concatenate fill text) width fill)
      text))

;; 0 以上の整数を、3桁ごとにコンマで区切る。 (format-number 1234567) => "1,234,567"
(defun format-number (value)
  (if (< value 1000)
      (to-string value)
      (concatenate (format-number (floor (/ value 1000)))
                   ","
                   (pad-left (to-string (mod value 1000)) 3 "0"))))

;; 0 以上の数を、小数点以下 digits 桁の文字にする。 (format-fixed 66.666 1) => "66.7"
(defun format-fixed (value digits)
  (let* ((scale (expt 10 digits))
         (scaled (round (* value scale)))
         (whole (to-string (floor (/ scaled scale)))))
    (if (= digits 0)
        whole
        (concatenate whole "." (pad-left (to-string (mod scaled scale)) digits "0")))))

;; SVG の文字や属性に入れられない1文字を、置き換える。
(defun escape-xml-character (character)
  (cond ((equal character "&") "&amp;")
        ((equal character "<") "&lt;")
        ((equal character ">") "&gt;")
        ((equal character "\"") "&quot;")
        ((equal character "'") "&apos;")
        (t character)))

;; SVG の文字や属性に入れられない文字を、置き換える。
(defun escape-xml (text)
  (do ((index 0 (+ index 1))
       (escaped "" (concatenate escaped (escape-xml-character (subseq text index (+ index 1))))))
      ((= index (length text)) escaped)))
