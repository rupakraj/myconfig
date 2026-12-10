;;; writing_config.el --- org, markdown and other writing setup -*- lexical-binding: t; -*-

;; Loaded from init.el. Machine-specific paths (e.g. the thesis export
;; script) are set in projects.el, which is not committed.

;;; code:

;; Org from tecosaur's dev branch (has the new org-latex-preview system).
;; Installed once via package-vc; must come before anything that loads Org.
;; After the first install, run `make` once in ~/.emacs.d/elpa/org-mode/
;; See https://abode.karthinks.com/org-latex-preview/
;; (unless (package-installed-p 'org-mode)
;;  (package-vc-install '(org-mode :url "https://code.tecosaur.net/tec/org-mode"
;;                                 :branch "dev"
;;                                 :lisp-dir "lisp")))

;; Make sure this Org shadows the one built into Emacs
(let ((org-lisp (expand-file-name "elpa/org-mode/lisp" user-emacs-directory)))
  (when (file-directory-p org-lisp)
    (add-to-list 'load-path org-lisp)))


;; spell checking
(use-package jinx
  :hook (org-mode . jinx-mode)
  :bind ("M-$" . jinx-correct))


;; org mode
(setq org-adapt-indentation t)
(setq org-support-shift-select t)
(setq sentence-end-double-space nil)

(add-hook 'org-mode-hook 'flyspell-mode)
(add-hook 'org-mode-hook 'display-line-numbers-mode)

(setq org-hide-emphasis-markers t      ; *bold* shows as bold, without the stars
      org-hide-leading-stars t         ; *** Heading → only the last star is visible
      org-startup-indented t           ; indents text under its heading
      org-startup-with-inline-images t ; shows images inside the buffer
      org-image-actual-width '(600)    ; caps image width at 600px
      org-ellipsis " ▾")


;; Nicer headings, lists, checkboxes, tables, code blocks and tags
;;(use-package org-modern
;;  :ensure t
;;  :hook (org-mode . org-modern-mode))

;; Shows the hidden *markers* again only while your cursor is on them
(use-package org-appear
  :ensure t
  :hook (org-mode . org-appear-mode)
  :custom (org-appear-autolinks t))

;; Keeps text in a centered, readable column, like a page
;;(use-package olivetti
;;  :ensure t
;;  :hook (org-mode . olivetti-mode)
;;  :custom (olivetti-body-width 90))

;; Proportional font for prose, monospace for code and tables
;;(use-package mixed-pitch
;;  :ensure t
;;  :hook (org-mode . mixed-pitch-mode))

;; Aligns table columns by pixel width, so they stay straight with scaled fonts
;; and inline images
(use-package valign
  :hook ((org-mode . valign-mode)
         (markdown-mode . valign-mode)))

;; Renders LaTeX automatically as the cursor leaves it, and shows the source when you return
(use-package org-fragtog
   :ensure t
   :hook (org-mode . org-fragtog-mode))

;; markdown mode
(use-package markdown-mode
  :ensure t
  :mode ("\\.md\\'" . gfm-mode)
  :init
  (setq markdown-command
      "pandoc -s --toc --mathjax --embed-resources \
       -c ~/.config/emacs/github-markdown.min.css \
       -H <(echo '<style>body { box-sizing: border-box; min-width: 200px; max-width: 980px; margin: 0 auto; padding: 45px; }</style>')\
"))

(use-package markdown-preview-mode
  :ensure t
  :config
  (setq markdown-preview-stylesheets '("~/.config/emacs/github-markdown.min.css")))

;; org mode

;;Native LaTeX previews (part of tecosaur's Org, not a separate package)
;; (use-package org-latex-preview
;;   :ensure nil                                ; ships with Org, don't fetch it
;;   :after org
;;   :hook (org-mode . org-latex-preview-mode)  ; show source when cursor enters, image when it leaves
;;   :config
;;   (setq org-startup-with-latex-preview t     ; preview all fragments on opening a file
;;         org-latex-preview-process-default 'dvisvgm
;;         org-latex-preview-numbered t         ; number equations correctly across the buffer
;;         org-latex-preview-mode-display-live t ; live preview while you edit an equation
;;         org-latex-preview-mode-update-delay 0.25)
;;   (plist-put org-latex-preview-appearance-options :page-width 0.8)

;;   ;; Center display math (\[...\] and equation environments)
;;   (defun my/org-latex-preview-uncenter (ov)
;;     (overlay-put ov 'before-string nil))
;;   (defun my/org-latex-preview-recenter (ov)
;;     (overlay-put ov 'before-string (overlay-get ov 'justify)))
;;   (defun my/org-latex-preview-center (ov)
;;     (save-excursion
;;       (goto-char (overlay-start ov))
;;       (when-let* ((elem (org-element-context))
;;                   ((or (eq (org-element-type elem) 'latex-environment)
;;                        (string-match-p "^\\\\\\[" (org-element-property :value elem))))
;;                   (img (overlay-get ov 'display))
;;                   (prop `(space :align-to (- center (0.55 . ,img))))
;;                   (justify (propertize " " 'display prop 'face 'default)))
;;         (overlay-put ov 'justify justify)
;;         (overlay-put ov 'before-string (overlay-get ov 'justify)))))
;;   (define-minor-mode org-latex-preview-center-mode
;;     "Center equations previewed with `org-latex-preview'."
;;     :global nil
;;     (if org-latex-preview-center-mode
;;         (progn
;;           (add-hook 'org-latex-preview-overlay-open-functions
;;                     #'my/org-latex-preview-uncenter nil :local)
;;           (add-hook 'org-latex-preview-overlay-close-functions
;;                     #'my/org-latex-preview-recenter nil :local)
;;           (add-hook 'org-latex-preview-overlay-update-functions
;;                     #'my/org-latex-preview-center nil :local))
;;       (remove-hook 'org-latex-preview-overlay-close-functions
;;                    #'my/org-latex-preview-recenter :local)
;;       (remove-hook 'org-latex-preview-overlay-update-functions
;;                    #'my/org-latex-preview-center :local)
;;       (remove-hook 'org-latex-preview-overlay-open-functions
;;                    #'my/org-latex-preview-uncenter :local)))
;;   (add-hook 'org-mode-hook #'org-latex-preview-center-mode))


;; heading sizes, on top of the theme's colors.
;; face-spec-set rather than custom-set-faces, which Custom copies into custom.el
(with-eval-after-load 'org-faces
  (face-spec-set 'org-document-title '((t (:height 1.6 :weight bold))))
  (face-spec-set 'org-level-1 '((t (:height 1.4 :weight bold))))
  (face-spec-set 'org-level-2 '((t (:height 1.25 :weight bold))))
  (face-spec-set 'org-level-3 '((t (:height 1.1 :weight bold)))))


(setq-default fill-column 80)
(add-hook 'org-mode-hook 'auto-fill-mode)


(org-babel-do-load-languages
 'org-babel-load-languages
 '((dot . t)))


;; PhD thesis: adds "C-c C-e T" (Thesis) to the Org export menu.
;; The path is machine-specific, so it's set in projects.el.
(defvar my/thesis-export-file nil
  "Thesis export.el that adds the Org export menu entry. Set in projects.el.")

(with-eval-after-load 'ox
  (when (and my/thesis-export-file (file-exists-p my/thesis-export-file))
    (load my/thesis-export-file nil t)
    (setq thesis-pdf-viewer "evince")))

;;; org mode end here

;;; writing_config.el ends here


