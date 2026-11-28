;;; カードの設定。

;; 集計するアカウント。
(setq *login* "ike-keichan")

;; 言語のカードに載せない言語。
(setq *hidden-languages* (list "HTML" "CSS"))

;; 言語の集計に入れないリポジトリ。自分で書いたものではないプログラムが、大半を占めるもの。
(setq *language-excluded-repositories* (list "student-internship"))

;; 言語のカードに載せる言語の数。
(setq *language-count* 6)
