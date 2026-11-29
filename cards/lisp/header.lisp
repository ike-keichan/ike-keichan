;;; 見出しの帯。名前と、再帰で描く図形（木、シェルピンスキーの三角形）を並べる。

;;; ---------------------------------------------------------------------------
;;; 再帰で描く図形

;; 度を、ラジアンにする。
(defun radians (degrees)
  (/ (* degrees (pi)) 180.0))

;; 木の形を、再帰で描く。枝の線の要素のリストを返す。
;; (x, y) から、角度 angle（度。上向きが 90）の向きに、長さ length の枝を1本描き、
;; その先から、左右に傾けた、短い枝を2本、同じ手順で描く。depth が 0 になったら、終わる。
(defun fractal-tree (x y length angle depth color)
  (if (= depth 0)
      nil
      (let ((end-x (+ x (* length (cos (radians angle)))))
            (end-y (- y (* length (sin (radians angle))))))
        (cons `(line (:x1 ,(* 1.0 x) :y1 ,(* 1.0 y) :x2 ,end-x :y2 ,end-y
                      :stroke ,color :stroke-width ,(* 0.45 depth) :stroke-linecap "round"
                      :opacity ,(if *animate* 0 (+ 0.35 (* 0.08 depth))))
                     ,@(animation "opacity" 0 (+ 0.35 (* 0.08 depth)) 0.25 (* (- 7 depth) 0.18)))
              (append (fractal-tree end-x end-y (* length 0.72) (+ angle 24) (- depth 1) color)
                      (fractal-tree end-x end-y (* length 0.72) (- angle 28) (- depth 1) color))))))

;; シェルピンスキーの三角形を、再帰で描く。三角形の要素のリストを返す。
;; (x, y) は左下の角、size は1辺の長さである。
;; 三角形を、上、左下、右下の、半分の大きさの3つに分けることを、depth 回くり返す。
(defun sierpinski (x y size depth color)
  (sierpinski-part x y size depth color y (* size 0.866)))

;; sierpinski の、再帰の本体。base は、全体の下端の位置、height は、全体の高さである。
;; 動きを付けるときは、下の段にある三角形から順に現れるように、高さに応じて、現れる時刻をずらす。
(defun sierpinski-part (x y size depth color base height)
  (if (= depth 0)
      (list `(polygon (:points ,(concatenate (format-fixed x 2) "," (format-fixed y 2) " "
                                             (format-fixed (+ x size) 2) "," (format-fixed y 2) " "
                                             (format-fixed (+ x (/ size 2.0)) 2) ","
                                             (format-fixed (- y (* size 0.866)) 2))
                       :fill ,color
                       ,@(hidden-until-animated))
                      ,@(animation "opacity" 0 1 0.25 (* 1.25 (/ (- base y) (* 1.0 height))))))
      (let ((half (/ size 2.0)))
        (append (sierpinski-part x y half (- depth 1) color base height)
                (append (sierpinski-part (+ x half) y half (- depth 1) color base height)
                        (sierpinski-part (+ x (/ half 2.0)) (- y (* half 0.866)) half (- depth 1)
                                         color base height))))))

;;; ---------------------------------------------------------------------------
;;; 見出しの帯

(setq *header-height* 140)

;; 見出しの帯の、枠と中身をまとめた画像の要素を返す。
(defun header-frame (theme body)
  `(svg (:xmlns "http://www.w3.org/2000/svg"
         :width ,*wide-card-width* :height ,*header-height*
         :viewBox ,(concatenate "0 0 " (to-string *wide-card-width*) " " (to-string *header-height*))
         :role "img" :aria-label ,*login*)
     (title () ,*login*)
     (rect (:x 0.5 :y 0.5 :width ,(- *wide-card-width* 1) :height ,(- *header-height* 1) :rx 6
            :fill ,(getf theme :background) :stroke ,(getf theme :border)))
     ,@body))

;; 名前を、1組のかっこで囲んだ見出しと、その下のアカウントの名前の要素のリストを返す。
;; x は横の位置、anchor は、その位置に対するそろえ方（"middle" か "start"）である。
(defun header-title (theme x anchor)
  (list `(text (:x ,x :y 80 :font-size 24 :font-weight 700 :text-anchor ,anchor
                :font-family ,*code-font-family* :xml:space "preserve")
               (tspan (:fill ,(getf theme :accent)) "(")
               (tspan (:fill ,(getf theme :title)) ,*display-name*)
               (tspan (:fill ,(getf theme :accent)) ")"))
        `(text (:x ,x :y 104 :font-size 13 :text-anchor ,anchor
                :font-family ,*code-font-family* :fill ,(getf theme :label))
               ,*login*)))

;; 見出しの帯の要素を返す。木、三角形、名前、三角形、木の順に、左右対称に並べる。
;; 木と三角形の色は、互い違いにする。
(defun header (theme)
  (header-frame
   theme
   (append
    (fractal-tree 70 132 30 90 7 (getf theme :accent))
    (append
     (sierpinski 142 118 52 4 (getf theme :title))
     (append
      (sierpinski 446 118 52 4 (getf theme :accent))
      (append
       (fractal-tree 570 132 30 90 7 (getf theme :title))
       (header-title theme (/ *wide-card-width* 2) "middle")))))))

;; 見出しの帯を、SVG の文字で返す。
(defun render-header (theme)
  (render-svg (header theme)))
