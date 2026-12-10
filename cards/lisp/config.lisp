;;; カードの設定。

;; 集計するアカウント。
(setq *login* "ike-keichan")

;; 見出しの帯に、大きく表示する名前。
(setq *display-name* "Keisuke Ikeda")

;; 言語のカードに載せない言語。
(setq *hidden-languages* (list "HTML" "CSS"))

;; 言語の集計に入れないリポジトリ。自分で書いたものではないプログラムが、大半を占めるもの。
(setq *language-excluded-repositories* (list "student-internship"))

;; 言語のカードに載せる言語の数。
(setq *language-count* 6)

;; README にカードを置くリポジトリ。1つは (リポジトリの名前 置き方) の形である。
;; 置き方は、:wide（カード2つ分の幅）か、:half（カード1つ分の幅。2枚を横に並べる）である。
(setq *repository-cards*
      (list (list "kei-lisp" :wide)
            (list "kei-lisp-plugin-graphics" :half)
            (list "kei-lisp-web" :half)
            (list "sandbox-nextjs" :half)
            (list "sandbox-wasm" :half)
            (list "sandbox-fastapi" :half)
            (list "sandbox-clojure" :half)))

;; 最近の活動のカードに載せないリポジトリ。
(setq *recent-excluded-repositories* (list "ike-keichan"))

;; 最近の活動のカードに載せるリポジトリの数。
(setq *recent-count* 5)
