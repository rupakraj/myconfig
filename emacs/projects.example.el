;;; projects.example.el --- template for projects.el -*- lexical-binding: t; -*-

;; Copy to projects.el (gitignored) and fill in your own values.

(setq my/dashboard-title "Emacs")

;; Each entry is (LABEL . PATH). The first folder is where Emacs "starts".
(setq my/dashboard-folders
      '(("Notes"        . "~/notes/")
        ("Emacs config" . "~/.config/emacs/")))

;; Optional: an export.el that adds an entry to the Org export menu.
;; (setq my/thesis-export-file "~/path/to/export.el")

;;; projects.example.el ends here
