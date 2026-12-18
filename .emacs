
;;; init.el --- Android Emacs: Org-focused config -*- lexical-binding: t; -*-
;; Ported from a Doom config. Vanilla Emacs 30+, no Doom macros.

(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)
(setq use-package-always-ensure t)

(defconst my/android (eq system-type 'android))

(global-set-key (kbd "<volume-up>") #'execute-extended-command)

(global-auto-revert-mode 1)

;; --- Basics -----------------------------------------------------------
(setq org-directory (if my/android "/sdcard/org/" "~/org/")
      create-lockfiles nil
      auto-save-default nil
      make-backup-files nil
      scroll-margin 5)
(setq-default tab-width 2)

(setq initial-buffer-choice org-directory)

;; --- Touchscreen ------------------------------------------------------
(when my/android
  (setq touch-screen-display-keyboard t) ; show on-screen keyboard in buffers
  (tool-bar-mode 1)
  (menu-bar-mode 1))

;; --- Font (first one installed wins) ----------------------------------
(let ((font (seq-find (lambda (f) (find-font (font-spec :name f)))
                      '("JetBrains Mono" "Noto Sans" "DejaVu Sans Mono"
                        "Droid Sans Mono" "Monospace"))))
  (when font
    (set-face-attribute 'default nil :family font
                        :height (if my/android 165 120))))

(when my/android
  (define-key local-function-key-map (kbd "<volume-up>")
              #'tool-bar-event-apply-meta-modifier))

(when my/android
  (define-key key-translation-map (kbd "<volume-down>") (kbd "C-c"))
  ;; keep M-x one tap away: Volume Up, then x
  (global-set-key (kbd "C-c x") #'execute-extended-command))

;; --- Theme ------------------------------------------------------------
(use-package catppuccin-theme
  :config
  (setq catppuccin-flavor 'mocha)
  (load-theme 'catppuccin t))

;; --- Org --------------------------------------------------------------
(use-package org
  :ensure nil ; built in
  :config
  (setq org-hide-emphasis-markers t
        org-pretty-entities t
        org-startup-indented t
        org-auto-align-tags nil
        org-tags-column 0
        org-catch-invisible-edits 'show-and-error
        org-special-ctrl-a/e t
        org-insert-heading-respect-content t)

  ;; org-tempo: <sh, <py, <nix, <el, <p
  (require 'org-tempo)
  (add-to-list 'org-structure-template-alist '("sh"  . "src shell"))
  (add-to-list 'org-structure-template-alist '("py"  . "src python"))
  (add-to-list 'org-structure-template-alist '("nix" . "src nix"))
  (add-to-list 'org-structure-template-alist '("el"  . "src emacs-lisp"))
  (tempo-define-template "my-property"
    '(":PROPERTIES:" p ":END:" >)
    "<p" "Insert a property drawer" 'org-tempo-tags))

(use-package org-modern
  :hook ((org-mode . org-modern-mode)
         (org-agenda-finalize . org-modern-agenda))
  :config
  (setq org-modern-star '("●" "○" "•" "◦")))

;; Checkboxes use org-modern's defaults: your custom ones need a Nerd Font.

;; --- Agenda -----------------------------------------------------------
(global-set-key (kbd "C-c o a") #'org-agenda)

(setq org-modern-checkbox
      '((?X  . "✓")
        (?-  . "◇")
        (?\s . "✗")))
(setq org-agenda-custom-commands
      '(("d" "Done tasks" todo "DONE"
         ((org-agenda-overriding-header "Completed Tasks")))))

;; Every .org file under org-directory, minus Syncthing's version/conflict files
(advice-add 'org-agenda :before
            (lambda (&rest _)
              (setq org-agenda-files
                    (seq-remove
                     (lambda (f) (string-match-p "\\.stversions\\|sync-conflict" f))
                     (directory-files-recursively org-directory "\\.org\\'")))))

(with-eval-after-load 'org-agenda
  (setq org-agenda-show-all-dates nil
        org-agenda-span 7
        org-agenda-start-day nil
        org-agenda-start-on-weekday nil
        org-agenda-use-time-grid nil
        org-agenda-block-separator ?─
        org-agenda-prefix-format '((agenda . "   %?-12t% s") (todo . "   ")
                                   (tags . "   ") (search . "   "))))

(use-package org-super-agenda
  :after org-agenda
  :config  ;; Plain-text headers: your Nerd Font glyphs would show as boxes on Android
  (setq org-super-agenda-groups
        '((:name " Today "   :time-grid t :date today :scheduled today :deadline today)
          (:name " Overdue " :scheduled past :deadline past)
          (:name " Planned " :anything t)))
  (org-super-agenda-mode 1))

;; --- Faces (same colors as your Doom config) --------------------------
(custom-set-faces
 '(org-document-title ((t (:foreground "#ddd4b4" :weight bold))))
 '(org-document-info-keyword ((t (:foreground "#9d8fa3"))))
 '(org-level-1 ((t (:foreground "#bfe6da" :weight bold))))
 '(org-level-2 ((t (:foreground "#e6e2bc" :weight bold))))
 '(org-level-3 ((t (:foreground "#e2cbe8" :weight bold))))
 '(org-level-4 ((t (:foreground "#eecccc" :weight bold))))
 '(org-todo ((t (:foreground "#f5b8c4" :weight bold))))
 '(org-scheduled ((t (:foreground "#eecccc"))))
 '(org-scheduled-today ((t (:foreground "#eecccc"))))
 '(org-agenda-structure ((t (:foreground "#ddd4b4" :weight bold))))
 '(org-agenda-date ((t (:foreground "#bfe6da" :weight bold))))
 '(org-agenda-date-today ((t (:foreground "#e6e2bc" :weight bold))))
 '(org-agenda-date-weekend ((t (:foreground "#bfe6da" :weight bold))))
 '(org-super-agenda-header ((t (:foreground "#1e1e2e" :background "#e2cbe8" :weight bold)))))

;;; init.el ends here
