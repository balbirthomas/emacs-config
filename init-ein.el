;;; init-ein.el --- EIN (Jupyter notebook client) configuration -*- lexical-binding: t; -*-

;;; Commentary:
;; EIN itself is packaged locally as `elpa-ein' and autoloaded, so
;; nothing here loads it at startup. Start it with `M-x ein:run', which
;; prompts for the notebook directory; stop it with `M-x ein:stop'.
;; Its inline-image setting is in init-custom.el.
;;
;; This file adds LaTeX rendering to EIN's markdown cells:
;;
;; - `C-c C-c' in a markdown cell shows its formulas as images;
;;   `C-c C-c' again shows the source for editing. `M-x
;;   toggle-ein-latex' does the same.
;; - Recognizes $...$, $$...$$, \(...\) and \[...\]; see
;;   `mathjax-delimiters'.
;; - Only formulas are rendered, not other markdown, and only in the
;;   current cell. The images are not saved with the notebook.
;;
;; It also makes request.el run its curl processes one at a time
;; (see `request-curl-under-flock'), because overlapping ones can wipe
;; the login cookie and make the first `ein:run' fail with a 403.
;;
;; EIN has no renderer of its own, but calls `math-preview-at-point' on
;; `C-c C-c' in a markdown cell if that function exists. It normally
;; comes from the math-preview package, which needs a separate program
;; installed with npm. Here it is an alias for `toggle-ein-latex',
;; which uses the mathjax package (packaged locally as `elpa-mathjax')
;; instead. Do not load math-preview as well: it would replace the
;; alias.
;;
;; Requires graphical Emacs with SVG support, and `node' on `exec-path'.

;;; Code:

(declare-function mathjax-typeset-region "mathjax" (start end))
(declare-function ein:worksheet-get-current-cell "ein-worksheet")
(declare-function ein:cell-input-pos-min "ein-cell" (cell))
(declare-function ein:cell-input-pos-max "ein-cell" (cell))

(defun toggle-ein-latex ()
  "Render LaTeX in the current EIN markdown cell, or show the source again.
Formulas are drawn as overlays, so the cell's text is unchanged. They
appear once MathJax, which runs in the background, returns them."
  (interactive)
  (require 'mathjax)
  (let* ((cell (ein:worksheet-get-current-cell))
         (beg (ein:cell-input-pos-min cell))
         (end (ein:cell-input-pos-max cell))
         (shown (seq-filter
                 (lambda (ov) (eq (overlay-get ov 'category) 'mathjax))
                 (overlays-in beg end))))
    (if shown
        (mapc #'delete-overlay shown)
      ;; EIN runs commands in a hidden buffer, but MathJax draws later,
      ;; so give it the buffer that is actually on screen. The extra
      ;; character lets it find the blank line it needs after a
      ;; multi-line formula at the end of the cell.
      (with-current-buffer (window-buffer)
        (mathjax-typeset-region beg (min (1+ end) (point-max)))))))

;; EIN calls this on C-c C-c in a markdown cell, if it is defined.
(defalias 'math-preview-at-point #'toggle-ein-latex)

;; Run request.el's curl processes one at a time.
;;
;; EIN talks to Jupyter through request.el, which starts a separate
;; curl process for every REST call, all sharing one cookie jar file
;; (~/.emacs.d/request/curl-cookie-jar) that holds the login cookie.
;; On exit curl first truncates that file, then writes a temp file and
;; renames it over the jar. A curl that starts in that window reads an
;; empty jar, gets "403 Forbidden", and on exit saves its empty jar,
;; wiping the login cookie for every later request. Right after
;; `ein:run' logs in, EIN fires several requests at once, so this hit
;; the first `ein:run' of a session as "ein:content-query-sessions--error
;; ... ERROR error DATA (http 403)"; a second login refilled the jar.
;;
;; `request--curl-command' is request.el's hook for the command line
;; that starts curl (the config, including the URL, goes on stdin).
;; Wrapping it in flock(1) on a lock file next to the jar makes each
;; curl wait until the previous one has finished saving the jar.
(declare-function request--curl-cookie-jar "request")

(defun request-curl-under-flock (orig)
  "Prefix ORIG's curl command with flock on the cookie jar's lock file."
  (if (executable-find "flock")
      (append (list "flock" (concat (request--curl-cookie-jar) ".lock"))
              (funcall orig))
    (funcall orig)))

(with-eval-after-load 'request
  (advice-add 'request--curl-command :around #'request-curl-under-flock))

(provide 'init-ein)
;;; init-ein.el ends here
