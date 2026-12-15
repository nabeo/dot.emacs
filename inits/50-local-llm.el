;;; 50-local-llm --- local LLM for Emacs
;;; Commentary:

;;; Code:
(use-package ellama
  :ensure t
  :if (executable-find "ollama")
  :bind ("C-c e" . ellama-transient-main-menu)
  :init
  (require 'llm)
  ;; setup key bindings
  ;; (setopt ellama-keymap-prefix "C-c e")
  ;; language you want ellama to translate to
  (setopt ellama-language "Japanese")
  ;; could be llm-openai for example
  (require 'llm-ollama)
  (require 'llm-gemini)
  ;; https://ollama.com/library
  ;; デフォルトのプロバイダー
  (setopt ellama-provider
	    (make-llm-ollama
	      :chat-model "gemma4:26b-mlx"
	      :embedding-model "embeddinggemma:300m-bf16"
        :default-chat-non-standard-params '(("num_ctx" . 32768))))
  (setopt ellama-summarization-provider
	    (make-llm-ollama
	     :chat-model "gemma4:e4b-it-qat"
	     :embedding-model "nomic-embed-text"
	     :default-chat-non-standard-params '(("num_ctx" . 32768))))
  ;; 翻訳用プロバイダー
  (setopt ellama-translation-provider
	  (make-llm-ollama
	   :chat-model "gemma4:e4b-it-qat"
	   :embedding-model "embeddinggemma:300m-bf16"))

  ;; ellama-provider-select で選択できる
  (setopt ellama-providers
	  '(
       ;; https://ollama.com/library/gemma4
       ("gemma4:26b-mlx"
         (make-llm-ollama
           :chat-model "gemma4:26b-mlx"
           :embedding-model "embeddinggemma:300m-bf16"))
       ("gemma4:e4b-it-qat"
         (make-llm-ollama
           :chat-model "gemma4:e4b-it-qat"
           :embedding-model "embeddinggemma:300m-bf16"))
       ;; https://ollama.com/library/gpt-oss-safeguard
       ("gpt-oss-safeguard:20b" .
         (make-llm-ollama
           :chat-model "gpt-oss-safeguard:20b"
           :embedding-model "embeddinggemma:300m-bf16"))
       ;; https://ollama.com/library/gpt-oss/tags
       ("gpt-oss:20b" .
         (make-llm-ollama
           :chat-model "gpt-oss:20b"
           :embedding-model "embeddinggemma:300m-bf16"))
       ))

  ;; Naming new sessions with llm
  (setopt ellama-naming-provider
	    (make-llm-ollama
	     :chat-model "gemma4:e2b-it-qat"
	     :embedding-model "nomic-embed-text"
	     :default-chat-non-standard-params '(("stop" . ("\n")))))
  (setopt ellama-naming-scheme 'ellama-generate-name-by-llm)

  ;; templates
  (setq ellama-define-word-prompt-template "%s の定義を教えて")
  (setq ellama-summarize-prompt-template "Text:\n%s\n要約して")
  (setq ellama-generate-commit-message-template "あなたは熟練プログラマーです。後の変更点をもとに簡潔なコミットメッセージを書いてください。コミットメッセージの形式は、1行目は変更点の要約、2行目は空行、それ以降の行は変更全体の詳細な説明、です。出力はプロンプト無しで最終的なコミットメッセージだけにしてください。\n\n変更点:\n%s\n")
  (setq ellama-code-review-prompt-template "以下のコードのレビューと改善案を日本語で教えてください:\n```\n%s\n```")
  )

(use-package gptel
  :ensure t
  :if (executable-find "ollama")
  :config
  ;; MCP integration
  (require 'gptel-integrations)

  ;; default model
  (setq gptel-backend (gptel-make-ollama "ollama"
                        :host "localhost:11434"
                        :models '(
                                   ;; https://ollama.com/library/gemma4
                                   gemma4:26b-mlx
                                   ;; https://ollama.com/library/gpt-oss/tags
                                   gpt-oss:20b
                                   ;; https://ollama.com/library/gpt-oss-safeguard
                                   gpt-oss-safeguard:20b
                                   )
                        :request-params '(:options (:num_ctx 131072))
                        :stream t
                        ))

  (setq gptel-use-curl t)
  (setq gptel-use-tools t)
  (setq gptel-confirm-tool-calls 'always)
  (setq gptel-include-tool-results 'auto)
  (setq gptel--system-message (concat gptel--system-message " Make sure to Japanese langugage."))
  )

(use-package gptel-magit
  :ensure t
  :after (gptel magit)
  :hook (magit-mode . gptel-magit-install)
  )

(provide '50-local-llm)
;;; 50-local-llm.el ends here
