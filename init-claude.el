;;; init-claude.el --- Claude Code integration -*- lexical-binding: t; -*-

;;; Commentary:
;; Settings for claude-code-ide, packaged locally as
;; `elpa-claude-code-ide'. It is autoloaded, so nothing here loads it or
;; starts Claude: that happens only on request.
;;
;; - `M-x claude-code-ide-menu' shows all the commands.
;; - `M-x claude-code-ide' starts Claude for the current project.
;; - `M-x claude-code-ide-stop' stops it; `M-x claude-code-ide-stop-all'
;;   stops every session in the project (with `C-u', in all projects).
;;
;; Hiding Claude's window (`M-x claude-code-ide-toggle') does not stop it.
;;
;; These variables must be set before the package loads, as the Elisp
;; execution setting is read at load time.

;;; Code:

(defvar claude-code-ide-cli-path)
(defvar claude-code-ide-terminal-backend)
(defvar claude-code-ide-enable-execute-code)

;; Use the Debian-packaged program, whatever else is on `exec-path'.
(setq claude-code-ide-cli-path "/usr/bin/claude")

;; Eat (Debian's elpa-eat) rather than the default, vterm.
(setq claude-code-ide-terminal-backend 'eat)

;; Do not let Claude evaluate Emacs Lisp in the running Emacs.
(setq claude-code-ide-enable-execute-code nil)

(provide 'init-claude)
;;; init-claude.el ends here
