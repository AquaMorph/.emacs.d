;;; init.el --- Emacs configuration -*- lexical-binding: t; -*-

; This configuration targets Emacs 29.1 and newer.
(when (version< emacs-version "29.1")
  (error "This configuration requires Emacs 29.1 or newer"))

; Emacs 31 warns about third-party Lisp without a lexical-binding cookie,
; including system site-start files and packages loaded before init.el.
(add-to-list 'warning-suppress-log-types '(files missing-lexbind-cookie))

(load (expand-file-name "packages.el" user-emacs-directory))

; Make Emacs Happy
(custom-set-faces)
(setq custom-file
      (expand-file-name "package-selected-packages.el" user-emacs-directory))
(load custom-file 'noerror 'nomessage)
(if (memq 'cyberpunk (custom-available-themes))
    (load-theme 'cyberpunk t)
  (message "Cyberpunk theme is not installed; run M-x aqua-install-packages"))
(put 'upcase-region 'disabled nil)

(defun aqua-enable-flyspell ()
  "Enable Flyspell when a configured spellchecker is available."
  (when (and ispell-program-name
             (executable-find ispell-program-name))
    (flyspell-mode 1)))

(defun aqua-enable-olivetti ()
  "Enable Olivetti in the current buffer when installed."
  (when (require 'olivetti nil t)
    (olivetti-mode 1)))

(defun aqua-enable-imenu-list ()
  "Enable Imenu List in the current buffer when installed."
  (when (require 'imenu-list nil t)
    (imenu-list-minor-mode 1)))

(add-hook 'org-mode-hook (lambda () (aqua-enable-flyspell) (visual-line-mode t)))
(add-hook 'markdown-mode-hook (lambda () (aqua-enable-flyspell) (visual-line-mode t) (aqua-enable-olivetti)))
(add-hook 'c-mode-common-hook (lambda() (imenu-add-to-menubar "Imenu")))
(add-hook 'python-mode-hook #'aqua-enable-imenu-list)
(add-hook 'python-ts-mode-hook #'aqua-enable-imenu-list)

; Screenplay writing
(dolist (function '(aqua-enable-olivetti aqua-enable-imenu-list
                    aqua-enable-flyspell nolinum screenplayfont))
  (add-hook 'fountain-mode-hook function t))

; Language-aware completion for Python and Go.
(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               '((python-mode python-ts-mode) . ("pylsp")))
  (add-to-list 'eglot-server-programs
               '((go-mode go-ts-mode) . ("gopls"))))

(defun aqua-eglot-server ()
  "Return the configured language server for the current buffer."
  (cond
   ((derived-mode-p 'python-mode 'python-ts-mode) "pylsp")
   ((derived-mode-p 'go-mode 'go-ts-mode) "gopls")))

(defun aqua-eglot-status ()
  "Report language server availability and Eglot status for this buffer."
  (interactive)
  (let* ((server (aqua-eglot-server))
         (path (and server (executable-find server))))
    (cond
     ((not server)
      (message "No automatic Eglot setup for %s; configured for Python and Go" major-mode))
     ((not path)
      (message "%s not found in exec-path. Install with: %s; then ensure its bin directory is in exec-path and run M-x eglot"
               server
               (if (equal server "pylsp")
                   "pipx install python-lsp-server"
                 "go install golang.org/x/tools/gopls@latest")))
     (t
      (message "%s found at %s; Eglot %s"
               server path
               (if (and (featurep 'eglot) (eglot-current-server))
                   "connected"
                 "not connected; run M-x eglot"))))))

(defun aqua-eglot-ensure ()
  "Start Eglot when the current language's server is installed."
  (let ((server (aqua-eglot-server)))
    (when (and server (executable-find server))
      (require 'eglot)
      (eglot-ensure))))

(dolist (hook '(python-mode-hook python-ts-mode-hook
                go-mode-hook go-ts-mode-hook))
  (add-hook hook #'aqua-eglot-ensure))

; Corfu provides the completion popup; M-TAB still works without it.
(setq corfu-auto t
      corfu-auto-delay 0.2
      corfu-auto-prefix 2)
(if (require 'corfu nil t)
    (global-corfu-mode 1)
  (message "Corfu is not installed; run M-x aqua-install-packages"))

; Built-in minibuffer navigation and persistent file history.
(fido-vertical-mode 1)
(recentf-mode 1)
(save-place-mode 1)

; Make Emacs look nicer
(menu-bar-mode 1)
(defun aqua-configure-menu-bar (frame)
  "Show the menu bar only on graphical FRAMEs."
  (set-frame-parameter frame 'menu-bar-lines
                       (if (display-graphic-p frame) 1 0)))
(add-hook 'after-make-frame-functions #'aqua-configure-menu-bar)
(dolist (frame (frame-list))
  (aqua-configure-menu-bar frame))
(when (fboundp 'scroll-bar-mode)
  (scroll-bar-mode -1))
(when (fboundp 'tool-bar-mode)
  (tool-bar-mode -1))
(setq inhibit-startup-screen t)
(setq-default left-fringe-width 2
              right-fringe-width 0)
(setq visible-bell 1)
(set-frame-parameter (selected-frame) 'alpha '(100 . 90))
 (add-to-list 'default-frame-alist '(alpha . (100 . 90)))

; Custom theme
(let ((class '((class color) (min-colors 89)))
    (aqua-blue "#0288d1")
    (aqua-white "#ffffff")
    (aqua-light-blue "#b3e5fc"))
  (set-face-background 'mode-line aqua-blue)
  (set-face-foreground 'mode-line aqua-white)
  (set-face-attribute 'fringe nil :background aqua-blue :foreground aqua-blue)
  (set-face-attribute 'line-number nil :height 140 :foreground aqua-blue)
  (set-face-attribute 'line-number-current-line nil
                      :height 140 :foreground aqua-blue)
  (set-face-attribute 'mode-line nil
                    :background aqua-blue
                    :foreground aqua-white
                    :box '(:line-width 4 :color "#0288d1")
                    :overline nil
                    :underline nil)
  (set-face-attribute 'mode-line-inactive nil
                    :background aqua-white
                    :foreground aqua-blue
                    :box '(:line-width 4 :color "#ffffff")
                    :overline nil
                    :underline nil))

(defun aqua-enable-rainbow ()
  "Enable color previews in the current buffer when installed."
  (when (require 'rainbow-mode nil t)
    (rainbow-mode 1)))

(dolist (hook '(css-mode-hook css-ts-mode-hook emacs-lisp-mode-hook))
  (add-hook hook #'aqua-enable-rainbow))

; Fonts
(add-to-list 'default-frame-alist '(font . "inconsolata-13"))
(defun screenplayfont ()
  "Use Courier Prime at 12 points in the current buffer only."
  (require 'face-remap)
  (face-remap-set-base 'default :family "Courier Prime" :height 120))

; Show line numbers only in programming buffers.
(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(defun nolinum ()
  "Disable line numbers in the current buffer only."
  (display-line-numbers-mode -1))

; Startup Window size
(add-to-list 'default-frame-alist '(width  . 120))
(add-to-list 'default-frame-alist '(height . 40))

; Spellcheck
(when (eq system-type 'windows-nt)
  (add-to-list 'exec-path "C:/Program Files/Hunspell/bin"))
(require 'ispell)
(setq ispell-program-name
      (or (executable-find "aspell")
          (executable-find "hunspell")))
(setq ispell-personal-dictionary
      (expand-file-name ".ispell" user-emacs-directory))

; Right click for spelling corrections
(eval-after-load "flyspell"
  '(progn
     (define-key flyspell-mouse-map [down-mouse-3] #'flyspell-correct-word)
     (define-key flyspell-mouse-map [mouse-3] #'undefined)))

(global-set-key (kbd "M-s s") 'ispell-word)

; Keep backups and uniquely named auto-saves out of working directories.
(let* ((backup-directory (expand-file-name "saves/" user-emacs-directory))
       (auto-save-directory (expand-file-name "auto-save/" backup-directory)))
  (make-directory auto-save-directory t)
  (setq backup-directory-alist `(("." . ,backup-directory))
        auto-save-file-name-transforms `((".*" ,auto-save-directory t))))
(setq backup-by-copying t
  delete-old-versions t
  kept-new-versions 6
  kept-old-versions 2
  version-control t)

; Windows navigation
(setq windmove-wrap-around t)
(global-set-key [?\C-\S-l] 'windmove-up)
(global-set-key [?\C-\S-k] 'windmove-down)
(global-set-key [?\C-\S-j] 'windmove-left)
(global-set-key [?\C-:] 'windmove-right)

; Automatically follow symbolic links
(setq vc-follow-symlinks t)
