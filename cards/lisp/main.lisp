;;; 起点。アカウントの数字から、書き出すファイル（名前と中身）のリストを作る。
;;;
;;; アカウントの数字（profile）は、次の形のリストである。
;;;
;;;   (:commits 100 :pull-requests 20 :issues 3 :followers 4 :account-months 30
;;;    :repositories ((:name "a" :stars 1
;;;                    :languages ((:name "Lisp" :color "#3fb68b" :size 1200)))))

;; 配色1つ分の、ファイルのリストを返す。
(defun theme-card-files (profile languages theme)
  (list (list (concatenate "stats-" (getf theme :name) ".svg")
              (render-stats-card profile theme))
        (list (concatenate "languages-" (getf theme :name) ".svg")
              (render-languages-card languages theme))
        (list (concatenate "trophies-" (getf theme :name) ".svg")
              (render-trophies profile theme))))

;; すべての配色の、ファイルのリストを返す。1つのファイルは (名前 中身) の形である。
(defun card-files (profile)
  (let ((languages (profile-languages profile)))
    (reduce (lambda (files theme) (append files (theme-card-files profile languages theme)))
            *themes*
            nil)))
