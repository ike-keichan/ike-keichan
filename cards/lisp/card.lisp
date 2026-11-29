;;; カードに共通する、枠と題。

;; カードを並べるときの、すきま。
(setq *card-gap* 12)

;; カードの幅。トロフィー2つ分（トロフィーの幅 151 が2つと、すきま1つ）にそろえる。
(setq *card-width* 314)

;; 幅の広いカードの幅。カード2つ分（トロフィー4つ分）にそろえる。
(setq *wide-card-width* (+ (* *card-width* 2) *card-gap*))

;; カードの高さ。並べたときにそろうように、すべてのカードで同じにする。
(setq *card-height* 170)

(setq *card-font-family* "'Segoe UI', 'Helvetica Neue', Arial, sans-serif")

;; 動きを付けるかどうか。t にすると、帯が伸びる、マス目が順に現れる、などの動きが付く。
;; 動きは、画像を開いたときに、一度だけ再生される。
(setq *animate* t)

;; 属性 attribute を、from から to まで変える動きの要素を、リストで返す。動きを付けないときは nil を返す。
;; duration は動く時間、begin は始まるまでの時間で、どちらも秒である。要素の子として、,@ で埋め込む。
(defun animation (attribute from to duration begin)
  (if *animate*
      (list `(animate (:attributeName ,attribute :from ,from :to ,to
                       :dur ,(concatenate (format-fixed duration 2) "s")
                       :begin ,(concatenate (format-fixed begin 2) "s")
                       :fill "freeze")))
      nil))

;; 動きを付けるときに、要素を最初は見えなくしておくための属性を、リストで返す。属性のリストに、,@ で埋め込む。
(defun hidden-until-animated ()
  (if *animate* (list :opacity 0) nil))

;; カードの枠と題を描き、中身（要素のリスト）を入れた、svg の要素を返す。
(defun card (theme width title body)
  `(svg (:xmlns "http://www.w3.org/2000/svg"
         :width ,width
         :height ,*card-height*
         :viewBox ,(concatenate "0 0 " (to-string width) " " (to-string *card-height*))
         :role "img"
         :aria-label ,title)
     (title () ,title)
     (rect (:x 0.5 :y 0.5
            :width ,(- width 1) :height ,(- *card-height* 1)
            :rx 6
            :fill ,(getf theme :background)
            :stroke ,(getf theme :border)))
     (g (:font-family ,*card-font-family*)
        (text (:x 20 :y 32 :font-size 16 :font-weight 600 :fill ,(getf theme :title)) ,title)
        ,@body)))
