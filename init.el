;; Config
;; Maximize the window without native macOS fullscreen
(add-to-list 'default-frame-alist '(fullscreen . maximized))
(set-face-attribute 'default nil :family "JetBrainsMono Nerd Font" :height 160)

;; Highlighting helpers, used in both org/reg mode
(defun my/select-to-end-of-line ()
  (interactive)
  (unless (region-active-p)
    (push-mark (point) t t))
  (end-of-line))

(defun my/select-to-beginning-of-line ()
  (interactive)
  (unless (region-active-p)
    (push-mark (point) t t))
  (beginning-of-line))

(defun my/select-forward-word ()
  (interactive)
  (unless (region-active-p)
    (push-mark (point) t t))
  (forward-word))

(defun my/select-backward-word ()
  (interactive)
  (unless (region-active-p)
    (push-mark (point) t t))
  (backward-word))

(defun my/select-to-beginning-of-buffer ()
  (interactive)
  (unless (region-active-p)
    (push-mark (point) t t))
  (beginning-of-buffer))

(defun my/select-to-end-of-buffer ()
  (interactive)
  (unless (region-active-p)
    (push-mark (point) t t))
  (end-of-buffer))

(defun my/select-previous-line ()
  (interactive)
  (unless (region-active-p)
    (push-mark (point) t t))
  (previous-line))

(defun my/select-next-line ()
  (interactive)
  (unless (region-active-p)
    (push-mark (point) t t))
  (next-line))

;; Remove default emacs toolbar (keep macos traffic lights)
(tool-bar-mode -1)

;; Line numbers
(global-display-line-numbers-mode t)

;; Server
(require 'server)
(unless (server-running-p)
  (server-start))

;; Package setup
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)

;; Mac modifier keys
(setq mac-command-modifier 'meta)
(setq mac-option-modifier 'super)
(setq shift-select-mode t)

;; Packages
(use-package exec-path-from-shell
  :ensure t
  :config
  (exec-path-from-shell-initialize))

(use-package vterm
  :ensure t
  :config
  (define-key vterm-mode-map (kbd "M-{") #'previous-window-any-frame)
  (define-key vterm-mode-map (kbd "M-}") #'other-window)
  (define-key vterm-mode-map (kbd "M-w") #'my/kill-buffer-and-window))



(use-package org
  :config
  (define-key org-mode-map (kbd "M-{") #'previous-window-any-frame)
  (define-key org-mode-map (kbd "M-}") #'other-window)
  (define-key org-mode-map (kbd "M-S-<right>") #'my/select-to-end-of-line)
  (define-key org-mode-map (kbd "M-S-<left>") #'my/select-to-beginning-of-line)
  (define-key org-mode-map (kbd "S-s-<right>") #'my/select-forward-word)
  (define-key org-mode-map (kbd "S-s-<left>") #'my/select-backward-word)
  (define-key org-mode-map (kbd "M-S-<up>") #'my/select-previous-line)
  (define-key org-mode-map (kbd "M-S-<down>") #'my/select-next-line)
  (org-babel-do-load-languages
   'org-babel-load-languages
   '((ruby . t)
     (shell . t)
     (emacs-lisp . t)))
  (require 'org-tempo)
  (add-to-list 'org-structure-template-alist '("r" . "src ruby")))

(use-package vertico
  :ensure t
  :init (vertico-mode))

(use-package orderless
  :ensure t
  :config
  (setq completion-styles '(orderless basic)))

(use-package consult
  :ensure t)

(use-package consult-eglot
  :ensure t
  :after (consult eglot))

(use-package which-key
  :ensure t
  :config
  (setq which-key-idle-delay 0.5)
  (which-key-mode))

(use-package multiple-cursors
  :ensure t)

(use-package corfu
  :ensure t
  :custom
  (corfu-auto t)
  (corfu-auto-delay 0.2)
  (corfu-auto-prefix 1)
  :init (global-corfu-mode))

;; disable corfu in org mode
(add-hook 'org-mode-hook (lambda () (corfu-mode -1)))

;; Ruby / LSP
(use-package eglot
  :ensure t
  :hook (ruby-mode . eglot-ensure)
  :config
  (add-to-list 'eglot-server-programs
               '(ruby-mode . ("solargraph" "stdio")))
  (setq-default eglot-workspace-configuration
                '(:solargraph (:ignore ["tmp" "log" "vendor" "samples"]))))

(use-package rubocop
  :ensure t
  :hook (ruby-mode . rubocop-mode))

(add-hook 'ruby-mode-hook
          (lambda ()
            (add-hook 'after-save-hook
                      (lambda ()
                        (when (buffer-file-name)
                          (shell-command-to-string
                           (concat "rubocop -a --no-color "
                                   (shell-quote-argument (buffer-file-name))))
                          (revert-buffer t t t)))
                      nil t)))

(use-package doom-themes
  :ensure t
  :config
  (load-theme 'doom-tomorrow-night t))

;; Clipboard
(setq select-enable-clipboard t)

;; Keybindings
(keymap-global-set "<escape>" #'keyboard-escape-quit)
(keymap-global-set "M-k" #'execute-extended-command)
(keymap-global-set "s-q" #'save-buffers-kill-emacs)

(keymap-global-set "M-S-<right>" #'my/select-to-end-of-line)
(keymap-global-set "M-S-<left>" #'my/select-to-beginning-of-line)
(keymap-global-set "S-s-<right>" #'my/select-forward-word)
(keymap-global-set "S-s-<left>" #'my/select-backward-word)
(keymap-global-set "M-S-<up>" #'my/select-previous-line)
(keymap-global-set "M-S-<down>" #'my/select-next-line)

;; File management
(keymap-global-set "M-s" #'save-buffer)
(keymap-global-set "M-S" #'save-some-buffers)
(keymap-global-set "M-z" #'undo)
(keymap-global-set "M-Z" #'undo-redo)

;; Selection
(keymap-global-set "M-a" #'mark-whole-buffer)
(keymap-global-set "M-/" #'comment-or-uncomment-region)

;; Copy/paste
(keymap-global-set "M-c" #'kill-ring-save)
(keymap-global-set "M-v" #'yank)
(keymap-global-set "M-x" #'kill-region)

;; Buffers
(keymap-global-set "M-E" #'consult-buffer)
(keymap-global-set "M-e" #'consult-project-buffer)
(keymap-global-set "M-]" #'next-buffer)
(keymap-global-set "M-[" #'previous-buffer)
(keymap-global-set "M-}" #'other-window)
(keymap-global-set "M-{" #'previous-window-any-frame)

(defun my/kill-buffer-and-window ()
  (interactive)
  (kill-current-buffer)
  (delete-window))

(keymap-global-set "M-w" #'my/kill-buffer-and-window)

;; Delete file
(defun my/delete-current-file ()
  "Delete the current file and kill its buffer."
  (interactive)
  (let ((file (buffer-file-name)))
    (if file
        (when (yes-or-no-p (format "Delete %s? " file))
          (delete-file file)
          (kill-buffer))
      (message "Buffer is not visiting a file"))))

(keymap-global-set "M-<backspace>" #'my/delete-current-file)

;; New named buffer
(defun my/new-named-buffer (name)
  (interactive "sBuffer name: ")
  (switch-to-buffer (get-buffer-create name)))

(keymap-global-set "M-n" #'my/new-named-buffer)

;; New project file
(defun my-project-new-file ()
  "Create a new file relative to the current project root."
  (interactive)
  (let* ((project (project-current t))
         (root (project-root project))
         (file (read-file-name "New file: " root)))
    (make-directory (file-name-directory file) t)
    (find-file file)))

(keymap-global-set "M-N" #'my-project-new-file)

;; Finders
(keymap-global-set "M-f" #'consult-line)
(keymap-global-set "M-O" #'project-find-file)
(keymap-global-set "M-F" #'consult-ripgrep)
(keymap-global-set "M-o" #'consult-imenu)

;; Open dir/file anywhere from anywhere
(keymap-global-set "M-P" #'find-file)

;; Go to definition
(keymap-global-set "M-." #'xref-find-definitions)
(keymap-global-set "M-," #'xref-go-back)

;; Multicursor
(keymap-global-set "M-d" #'mc/mark-next-like-this)
(keymap-global-set "M-D" #'mc/mark-previous-like-this)

(defun my/mc-keyboard-quit ()
  (interactive)
  (mc/keyboard-quit)
  (deactivate-mark))

(define-key mc/keymap "<escape>" #'my/mc-keyboard-quit)

;; Chunk jumping
(keymap-global-set "M-<down>" #'forward-sentence)

(defun my-backward-sentence ()
  "Move backward to the start of the previous sentence."
  (interactive)
  (forward-sentence -1))

(keymap-global-set "M-<up>" #'my-backward-sentence)

;; Vterm
(defun my/open-vterm-below ()
  (interactive)
  (split-window-below)
  (other-window 1)
  (vterm))

(keymap-global-set "M-`" #'my/open-vterm-below)

;; Org mode
(defun my/new-org-file ()
  "Create a new org file, defaulting to project root."
  (interactive)
  (let* ((project (project-current nil))
         (default-dir (if project (project-root project) "~/"))
         (file (read-file-name "New org file: " default-dir nil nil ".org")))
    (let ((path (if (string-suffix-p ".org" file) file (concat file ".org"))))
      (split-window-right)
      (other-window 1)
      (find-file path))))

(keymap-global-set "M-i" #'my/new-org-file)

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages nil))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
