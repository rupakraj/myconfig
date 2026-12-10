;;; init.el --- main config -*- lexical-binding: t; -*-

;; Package archives, frame chrome and the theme are set in early-init.el.
;; Org, markdown and spell checking are in writing_config.el.
;; Machine-specific paths are in projects.el (gitignored).

;;; code:

;;; Startup

;; custom generated config redirected to custom.el
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(when (file-exists-p custom-file) (load custom-file))

;; use-package: auto-install missing packages
(setq use-package-always-ensure t)

;; Loaded early: it puts tecosaur's Org on the load-path, which must
;; happen before anything loads Org.
(load (expand-file-name "writing_config.el" user-emacs-directory) nil t t)

;; projects.el: dashboard title and folders, and the thesis export path.
;; (not projects.eld, which is project.el's own list)
;; It's gitignored; without it the dashboard's Folders section is just empty.
(defvar my/dashboard-folders nil
  "Folders listed on the dashboard, as (LABEL . PATH). Set in projects.el.")

(defvar my/dashboard-title "Emacs"
  "Banner title on the dashboard. Set in projects.el.")

(defvar my/projects-file (expand-file-name "projects.el" user-emacs-directory))

(defun my/load-projects ()
  "(Re)load `my/projects-file' so edits show up without restarting."
  (when (file-exists-p my/projects-file)
    (load my/projects-file nil t t)))

;; load once at startup too, so its settings (e.g. `my/thesis-export-file')
;; apply even when Emacs is opened on a file and the dashboard never renders
(my/load-projects)


;;; Files and encoding

;; UTF-8 everywhere
(prefer-coding-system 'utf-8)
(set-language-environment "English")

;; no backup or autosave files
(setq make-backup-files nil)
(setq auto-save-default nil)
(setq backup-directory-alist '((".*" . "~/.cache/emacs_backup/")))  ; only used if backups are turned back on

;; reload buffers when their file changes on disk (unsaved buffers are left alone)
(global-auto-revert-mode 1)
;; F5 reloads by hand; asks first only if there are unsaved edits
(global-set-key (kbd "<f5>") #'revert-buffer-quick)

;; warn before opening something huge
(setq large-file-warning-threshold (* 1 1024 1024))


;;; UI

(setq inhibit-startup-message t)
(tooltip-mode -1)
(blink-cursor-mode 1)
(setq blink-cursor-blinks 0)  ; 0 = blink forever
(setq-default cursor-type 'box)

(global-display-line-numbers-mode 1)
(global-hl-line-mode 1)
(column-number-mode 1)

;; mode line: green when focused, dark red when inactive or Emacs loses focus.
;; face-spec-set rather than custom-set-faces: Custom copies anything set with
;; custom-set-faces into custom.el, and these override the theme either way.
(face-spec-set 'mode-line '((t (:background "#2e5a2e" :foreground "#ffffff" :box nil))))
(face-spec-set 'mode-line-inactive '((t (:background "#3a1414" :foreground "#888888" :box nil))))

(defun my/modeline-update-focus ()
  "Green mode line while any Emacs frame has focus, dark red otherwise."
  ;; `unknown' (a terminal that doesn't report focus) counts as focused
  (if (seq-some #'frame-focus-state (frame-list))
      (set-face-attribute 'mode-line nil :background "#2e5a2e" :foreground "#ffffff")
    (set-face-attribute 'mode-line nil :background "#3a1414" :foreground "#888888")))

(add-function :after after-focus-change-function #'my/modeline-update-focus)


;;; Editing

(cua-mode 1)                         ; C-c / C-x / C-v copy, cut, paste
(setq-default indent-tabs-mode nil)  ; indent with spaces
(setq-default tab-width 4)
(electric-pair-mode 1)               ; auto-close brackets and quotes

(setq show-paren-style 'expression)  ; highlight the whole expression, not just the parens
(show-paren-mode 1)


;;; Completion

;; minibuffer: vertical candidate list, out-of-order matching, annotations
(use-package vertico
  :init (vertico-mode))

(use-package orderless
  :custom (completion-styles '(orderless basic)))

(use-package marginalia
  :init (marginalia-mode))

;; in-buffer autocomplete popup
(use-package corfu
  :init (global-corfu-mode 1)
  :custom
  (corfu-auto t)          ; show the popup automatically as you type
  (corfu-auto-delay 0.1)  ; wait 0.1s after you stop typing before showing it
  (corfu-auto-prefix 2)   ; needs at least 2 characters typed before it triggers
  (corfu-cycle t)         ; wrap around when cycling candidates with arrows
  (corfu-preselect 'prompt))

;; snippet manager
(use-package tempel
  :bind (("M-+" . tempel-complete)   ; complete a template by name
         ("M-*" . tempel-insert))    ; pick a template from a list
  :init
  (setq tempel-path (expand-file-name "templates" user-emacs-directory))

  ;; make tempel's own completion-at-point work alongside corfu
  (defun my/tempel-setup-capf ()
    (setq-local completion-at-point-functions
                (cons #'tempel-expand
                      completion-at-point-functions)))
  (add-hook 'org-mode-hook 'my/tempel-setup-capf)
  (add-hook 'prog-mode-hook 'my/tempel-setup-capf))


;;; Tools

;; shows the keys available after a prefix like C-x
(use-package which-key
  :init (which-key-mode 1))

;; on-the-fly syntax checking
(use-package flycheck
  :init (global-flycheck-mode 1))

;; terminal emulator; :commands autoloads it and tells the byte-compiler
;; that `vterm' exists
(use-package vterm
  :commands vterm)

;; C-` toggles a single vterm buffer
(defun my/toggle-vterm ()
  "Toggle a vterm window, keeping only one instance."
  (interactive)
  (if (get-buffer "*vterm*")
      (if (equal (buffer-name) "*vterm*")
          (previous-buffer)
        (switch-to-buffer "*vterm*"))
    (vterm)))

(global-set-key (kbd "C-`") 'my/toggle-vterm)


;;; Dashboard
;; start screen with folder links (from projects.el) + recent files

(use-package nerd-icons)  ; folder/file icons (uses Symbols Nerd Font Mono)

(use-package dashboard
  :demand t                         ; load at startup (:bind alone would defer it)
  :after nerd-icons
  :bind ("C-c d" . dashboard-open)  ; jump back to the dashboard anytime
  :custom
  (dashboard-banner-logo-title my/dashboard-title)
  (dashboard-startup-banner 'logo)
  (dashboard-center-content t)
  (dashboard-icon-type 'nerd-icons)
  (dashboard-set-heading-icons t)
  (dashboard-set-file-icons t)
  (dashboard-items '((folders . 10) (recents . 8)))
  :config
  (defun my/dashboard-insert-folders (list-size)
    "Insert the `my/dashboard-folders' section; RET opens the folder in dired."
    (my/load-projects)
    (dashboard-insert-section
     "Folders:"
     my/dashboard-folders
     list-size
     'folders
     (dashboard-get-shortcut 'folders)
     `(lambda (&rest _) (dired ,(cdr el)))
     (propertize (format "%-18s %s" (car el) (abbreviate-file-name (cdr el)))
                 'dashboard-path (expand-file-name (cdr el)))))

  (add-to-list 'dashboard-item-generators '(folders . my/dashboard-insert-folders))
  (add-to-list 'dashboard-item-shortcuts '(folders . "f"))      ; press f to jump to Folders
  (add-to-list 'dashboard-heading-icons '(folders . "nf-oct-file_directory"))

  ;; C-x C-f / M-x compile from the dashboard start in the first folder
  (add-hook 'dashboard-mode-hook
            (lambda ()
              (when my/dashboard-folders
                (setq default-directory
                      (file-name-as-directory
                       (expand-file-name (cdar my/dashboard-folders)))))))

  (dashboard-setup-startup-hook)        ; plain `emacs' with no file args
  (when (daemonp)                       ; every new `emacsclient -c' frame
    (setq initial-buffer-choice
          (lambda () (dashboard-open) (get-buffer dashboard-buffer-name)))))

;;; init.el ends here
