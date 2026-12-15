;;; 50-agent-shell --- agent-shell
;;; Commentary:

;;; Code:
(defvar my/agent-shell-upgrade-packages
  '(acp agent-shell agent-shell-attention agent-shell-consult shell-maker )
  "`my/agent-shell-upgrade' で更新するパッケージのリスト。
ELPA/MELPA のパッケージと :vc で入れたパッケージを区別せずに並べる。")

;; agent-shell で使用している npm パッケージを更新したときに agent-shell 側も追従させる必要がある。
(defun my/agent-shell-upgrade ()
  "agent-shell 関連で使用しているパッケージだけを更新する。"
  (interactive)
  (package-refresh-contents)
  (dolist (name my/agent-shell-upgrade-packages)
    (when-let* ((desc (package-get-descriptor name 'installed)))
      (condition-case err
          (if (package-vc-p desc)
              (package-vc-upgrade desc)
            (package-upgrade name))
        (user-error (message "%s" (error-message-string err)))))))

;; 以下の外部コマンドを手動で導入しておくこと
;; (:ensure-system-package は system-packages が未導入だと黙って無視されるのでつかわない)
;;   claude           : npm install -g @anthropic-ai/claude-code
;;   claude-agent-acp : npm install -g @agentclientprotocol/claude-agent-acp
;;                      agent-shell と Claude Code をつなぐ ACP ブリッジで
;;                      agent-shell-anthropic-claude-acp-command の既定値
(use-package agent-shell
  :ensure t
  :if (executable-find "claude")
  :bind (:map agent-shell-mode-map
          ("<backtab>" . agent-shell-cycle-session-mode))
  :config
  ;; デフォルトでは claude-code を使用する
  (setq agent-shell-preferred-agent-config 'claude-code)
  ;; claude 本体のログインセッションをつかう
  (setq agent-shell-anthropic-authentication
    (agent-shell-anthropic-make-authentication :login t))

  ;; パーミッション要求時に通知音を鳴らす
  ;; claude-agent-acp は ~/.claude/settings.json のフックを読むので Stop などは発火するが、
  ;; 権限確認は ACP 側で処理されるため Notification/permission_prompt は発火しない。その穴埋め。
  ;; ターン完了の通知は settings.json の Stop に任せる (ここで鳴らすと二重になる)
  (setq agent-shell-permission-responder-function
    (lambda (_permission)
      (start-process "agent-shell-notify" nil
        (expand-file-name "~/.local/bin/claude-cli-hook.sh"))
      nil))
  )

(use-package agent-shell-attention
  :ensure t
  :vc (:url "https://github.com/ultronozm/agent-shell-attention.el")
  :after agent-shell
  :demand t
  :bind (:map tab-prefix-map
          ;; 入力待ちのシェルにジャンプする
          ("j" . agent-shell-attention-jump))
  :config
  (agent-shell-attention-mode 1)
  )

(use-package agent-recall
  :ensure t
  :hook (agent-shell-mode . agent-recall-track-sessions)
  :bind (:prefix-map nabeo/agent-recall-map
          :prefix "C-c a"
          ("s" . agent-recall-consult-search)  ; 全文検索（トランスクリプトごとにまとめて表示）
          ("b" . agent-recall-browse)          ; プロジェクト×日時で一覧してプレビュー
          ("r" . agent-recall-resume)          ; 過去のセッションを再開
          ("i" . agent-recall-reindex))        ; 索引を作り直す
  :custom
  (agent-recall-search-paths '("~/src" "~/.emacs.d"))
  (agent-recall-index-file
    (expand-file-name "data/agent-recall-index.eld" user-emacs-directory))
  (agent-recall-metadata-file
    (expand-file-name "data/agent-recall-metadata.el" user-emacs-directory))

  ;; Search backend
  ;; consult-ripgrep (requires ripgrep + vertico/consult)
  (agent-recall-search-function 'consult-ripgrep)

  ;; Browse sort order
  ;; Most recently modified first (recommended — resumed sessions float to top)
  (agent-recall-browse-sort 'modified-desc))

(provide '50-agent-shell)
;;; 50-agent-shell.el ends here
