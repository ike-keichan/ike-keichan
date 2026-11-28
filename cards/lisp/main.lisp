;;; 起点。アカウントの数字から、書き出すファイル（名前と中身）のリストを作る。
;;;
;;; アカウントの数字（profile）は、次の形のリストである。
;;;
;;;   (:commits 100 :pull-requests 20 :issues 3 :followers 4 :account-months 30
;;;    :daily-counts (0 2 1 ...)                      ; 日ごとの活動の数。古い順
;;;    :calendar ((:date "2026-11-22" :weekday 0 :count 2) ...)  ; 直近の日。日曜から始まる
;;;    :repositories ((:name "a" :stars 1
;;;                    :languages ((:name "Lisp" :color "#3fb68b" :size 1200)))))

;; 配色1つ分の、ファイルのリストを返す。
(defun theme-card-files (profile languages theme)
  (list (list (concatenate "status-" (getf theme :name) ".svg")
              (render-status-board profile languages theme))
        (list (concatenate "stats-" (getf theme :name) ".svg")
              (render-stats-card profile theme))
        (list (concatenate "languages-" (getf theme :name) ".svg")
              (render-languages-card languages theme))
        (list (concatenate "trophies-" (getf theme :name) ".svg")
              (render-trophies profile theme))
        (list (concatenate "streaks-" (getf theme :name) ".svg")
              (render-streak-card profile theme))
        (list (concatenate "monthly-" (getf theme :name) ".svg")
              (render-monthly-card profile theme))
        (list (concatenate "contributions-" (getf theme :name) ".svg")
              (render-grass-card profile theme))))

;; すべての配色の、ファイルのリストを返す。1つのファイルは (名前 中身) の形である。
(defun card-files (profile)
  (let ((languages (profile-languages profile)))
    (reduce (lambda (files theme) (append files (theme-card-files profile languages theme)))
            *themes*
            nil)))
