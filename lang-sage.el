;;; lang-sage.el --- SageMath mode setup -*- lexical-binding: t; -*-

;;; Commentary:
;; Configures sage-shell-mode (adds `run-sage' as an alias for
;; `sage-shell:run-sage', eldoc in the Sage shell and source files,
;; "C-c l" to clear the shell buffer via `clear-comint-buffer' from
;; utility.el) and sage-shell-view (inline plots and LaTeX
;; preview).
;;
;; Uses the Debian-packaged SageMath: sage-shell-mode itself comes
;; from the elpa-sage-shell-mode package and the `sage' executable is
;; resolved via PATH (/usr/bin/sage from the sagemath package).
;; `sage-shell:sage-root' is left nil: a Debian install has no Sage
;; source tree (SAGE_ROOT), and sage-shell-mode works without one.

;;; Code:

(require 'use-package)
(require 'utility)

(use-package sage-shell-mode
  :demand t
  :init
  (setq sage-shell:use-simple-prompt t)
  (setq sage-shell:sage-root nil)
  (setq sage-shell:sage-executable (or (executable-find "sage") "sage"))
  :hook ((sage-shell-mode . eldoc-mode)
         (sage-shell:sage-mode . eldoc-mode)
         (sage-shell-mode . (lambda ()
                               (local-set-key (kbd "C-c l") 'clear-comint-buffer))))
  :config
  ;; Run SageMath by M-x run-sage instead of M-x sage-shell:run-sage
  (sage-shell:define-alias))

(use-package sage-shell-view
  :demand t
  :after sage-shell-mode
  :hook (sage-shell-after-prompt . sage-shell-view-mode))

(provide 'lang-sage)
;;; lang-sage.el ends here
