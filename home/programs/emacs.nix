{
  inputs,
  lib,
  pkgs,
  ...
}:

{
  # Emacs picks its own font and theme.
  stylix.targets.emacs.enable = false;

  # zls has to match the zig version it is built against; taking both from
  # the same nixpkgs revision keeps them in sync.
  home.packages = [
    pkgs.zig
    pkgs.zls
    pkgs.nerd-fonts.iosevka # used by Emacs
  ];

  # Needed so fonts installed through home.packages end up in fontconfig.
  fonts.fontconfig.enable = true;

  # extraConfig is loaded too late to affect startup GC or the first frame.
  # Emacs ignores this file if ~/.emacs.d or ~/.emacs exists.
  xdg.configFile."emacs/early-init.el".text = ''
    ;;; early-init.el -*- lexical-binding: t; -*-
    (setq gc-cons-threshold most-positive-fixnum)

    ;; Every `load' consults these handlers. Only jka-compr is needed this
    ;; early, for compressed Lisp files.
    (defvar my/file-name-handler-alist file-name-handler-alist)
    (setq file-name-handler-alist
          (and (rassq 'jka-compr-handler file-name-handler-alist)
               (list (rassq 'jka-compr-handler file-name-handler-alist))))
    (add-hook 'emacs-startup-hook
              (lambda ()
                (setq file-name-handler-alist
                      (delete-dups (append file-name-handler-alist
                                           my/file-name-handler-alist)))))
    (add-hook 'emacs-startup-hook
              (lambda () (setq gc-cons-threshold (* 64 1024 1024))))

    ;; Avoid resizing the frame while the font and bars are being set up.
    (setq frame-inhibit-implied-resize t)
    (push '(tool-bar-lines . 0) default-frame-alist)
    (push '(menu-bar-lines . 0) default-frame-alist)
    (push '(vertical-scroll-bars) default-frame-alist)
  '';

  programs.emacs = {
    enable = true;
    package = pkgs.emacs-pgtk;

    extraPackages = epkgs: with epkgs; [
      base16-theme
      acme-theme
      modus-themes
      organic-green-theme
      ef-themes
      catppuccin-theme
      doom-themes
      gruber-darker-theme
      nerd-icons
      consult
      dirvish
      dired-rainbow
      zig-mode
      magit
      company
      eglot
      epkgs."ido-completing-read+" # quoted: + is not valid in a bare Nix name
      smex
      eat
      doom-modeline
      toc-org
      org-fancy-priorities
      org-super-agenda
      nix-mode
      toml-mode
      yaml-mode
      markdown-mode
      elcord
      vi-tilde-fringe
      helpful
      diff-hl
      (treesit-grammars.with-all-grammars)
    ];

    extraConfig = lib.mkAfter ''
      ;;; init.el -*- lexical-binding: t; -*-

      ;; LSP servers send large messages; the default read size is small.
      (setq read-process-output-max (* 1024 1024))

      ;; Cheaper redisplay. This assumes no right-to-left text is edited.
      (setq-default bidi-paragraph-direction 'left-to-right)
      (setq bidi-inhibit-bpa t
            fast-but-imprecise-scrolling t
            redisplay-skip-fontification-on-input t
            inhibit-compacting-font-caches t
            jit-lock-defer-time 0
            ;; pgtk otherwise waits noticeably long for window events.
            pgtk-wait-for-event-timeout 0.001
            native-comp-async-report-warnings-errors 'silent)

      ;; Keep minified and very long-line files from freezing Emacs.
      (global-so-long-mode 1)

      ;; Nix installs and activates every package, so there is no need for
      ;; package.el setup or `use-package-always-ensure'.
      (require 'use-package)

      (setq custom-file (locate-user-emacs-file "custom.el"))
      (load custom-file 'noerror)

      ;; gruber-darker has no `lexical-binding' cookie; silence that warning.
      (add-to-list 'warning-suppress-types '(files missing-lexbind-cookie))

      ;;; Appearance

      (defun rc/get-default-font ()
        (cond
         ((eq system-type 'windows-nt) "Consolas-13")
         ((eq system-type 'gnu/linux) "Iosevka Nerd Font-20")))

      (add-to-list 'default-frame-alist `(font . ,(rc/get-default-font)))

      (tool-bar-mode 0)
      (menu-bar-mode 0)
      (scroll-bar-mode 0)
      (column-number-mode 1)
      (show-paren-mode 1)

      ;; Dirvish paints the selected row with `dirvish-hl-line', which
      ;; inherits `highlight'.  Themes that don't define `highlight' (all
      ;; base46 ones) get Emacs' built-in green.  Replace it with a faint tint
      ;; of the theme's own foreground over its background, and no foreground
      ;; so file colours stay intact.
      (defun my/blend-colors (fg bg alpha)
        "Mix FG into BG by ALPHA (0-1) and return a hex colour, or nil."
        (let ((f (and (stringp fg) (color-name-to-rgb fg)))
              (b (and (stringp bg) (color-name-to-rgb bg))))
          (when (and f b)
            (apply #'color-rgb-to-hex
                   (append (cl-mapcar (lambda (x y) (+ (* alpha x) (* (- 1 alpha) y)))
                                      f b)
                           '(2))))))

      (defun my/dirvish-subtle-highlight (&rest _)
        (let ((tint (my/blend-colors (face-attribute 'default :foreground nil t)
                                     (face-attribute 'default :background nil t)
                                     0.10)))
          (when (and tint (facep 'dirvish-hl-line))
            (set-face-attribute 'dirvish-hl-line nil
                                :inherit nil :foreground 'unspecified
                                :background tint :extend t))))
      (add-hook 'enable-theme-functions #'my/dirvish-subtle-highlight)

      ;; Theme options are plain variables, so no theme package is loaded
      ;; until it is picked.
      (setq acme-theme-black-fg t
            organic-green-boldless t
            organic-green-version 2
            catppuccin-flavor 'mocha
            ef-dream-palette-overrides
            '((bg-main "#131015")
              (bg-hl-line "#232224")
              (fg-mode-line "#f2ddcf")
              (bg-mode-line "#472b00")
              (yellow-cooler "#ff9f0a"))
            ef-elea-light-palette-overrides
            '((bg-main "#eefff4")))

      (load-theme 'gruber-darker t)
      ;; Dirvish shows the path in the header line; stop the theme from
      ;; painting it lighter than the buffer.
      (set-face-attribute 'header-line nil
                          :background 'unspecified
                          :inherit 'default)

      ;; base46-* themes (NvChad palettes), pinned through the flake input.
      (add-to-list 'custom-theme-load-path "${inputs.base46-emacs}")

      ;; C-t t: pick any installed theme from a list.
      (defun my/switch-theme ()
        "Disable the current theme(s) and load one chosen from all installed."
        (interactive)
        (let* ((names (mapcar #'symbol-name (custom-available-themes)))
               (choice (intern
                        (completing-read
                         "Theme: " names nil t nil nil
                         (and custom-enabled-themes
                              (symbol-name (car custom-enabled-themes)))))))
          (mapc #'disable-theme custom-enabled-themes)
          (load-theme choice t)))

      ;; Replaces `transpose-chars' on C-t, and on C-c t for quick access.
      (define-prefix-command 'my/theme-map)
      (global-set-key (kbd "C-t") 'my/theme-map)
      (define-key my/theme-map (kbd "t") #'my/switch-theme)
      (global-set-key (kbd "C-c t") #'my/switch-theme)

      ;; Terminals and file listings don't need line numbers.
      (dolist (hook '(prog-mode-hook text-mode-hook conf-mode-hook))
        (add-hook hook #'display-line-numbers-mode))

      ;;; General UI

      ;; A Lisp *scratch* would load every `prog-mode' package at startup.
      (setq initial-major-mode 'fundamental-mode
            initial-scratch-message nil)

      (setq inhibit-startup-screen t
            inhibit-startup-echo-area-message (user-login-name)
            frame-title-format nil
            ring-bell-function 'ignore
            use-short-answers t
            visible-bell nil)

      (tooltip-mode -1)
      (electric-pair-mode 1)

      ;;; Scrolling

      ;; Neovim-style scrolloff.
      (setq scroll-conservatively 101
            scroll-margin 8
            mouse-wheel-scroll-amount '(3 ((shift) . 1))
            mouse-wheel-progressive-speed nil)

      ;; Minibuffer prompts ("Find file:") use a theme colour, not grey.
      (defun my/minibuffer-prompt-face (&rest _)
        (set-face-attribute 'minibuffer-prompt nil
                            :inherit 'font-lock-function-name-face
                            :foreground 'unspecified))
      (add-hook 'enable-theme-functions #'my/minibuffer-prompt-face)
      (my/minibuffer-prompt-face)

      ;;; Indentation

      (setq-default indent-tabs-mode nil
                    tab-width 4
                    truncate-lines nil)

      ;;; Zoom

      (defun my/global-text-scale-adjust (amount)
        "Adjust default face height globally by AMOUNT tenths of a point."
        (let* ((current (face-attribute 'default :height nil 'default))
               (new (max 60 (+ current amount))))
          (set-face-attribute 'default nil :height new)))

      ;; C-= is there because C-+ needs Shift on most keyboards.
      (global-set-key (kbd "C-+") (lambda () (interactive) (my/global-text-scale-adjust 5)))
      (global-set-key (kbd "C-=") (lambda () (interactive) (my/global-text-scale-adjust 5)))
      (global-set-key (kbd "C--") (lambda () (interactive) (my/global-text-scale-adjust -5)))

      (global-set-key (kbd "<C-wheel-up>")    (lambda () (interactive) (my/global-text-scale-adjust 5)))
      (global-set-key (kbd "<C-wheel-down>")  (lambda () (interactive) (my/global-text-scale-adjust -5)))
      (global-set-key (kbd "<C-wheel-left>")  (lambda () (interactive) (my/global-text-scale-adjust -5)))
      (global-set-key (kbd "<C-wheel-right>") (lambda () (interactive) (my/global-text-scale-adjust 5)))

      ;;; Neovim-like details
      (use-package consult
        :bind (("C-s" . consult-line)))

      ;; `~' on lines past the end of the buffer.
      (use-package vi-tilde-fringe
        :hook ((prog-mode text-mode) . vi-tilde-fringe-mode))

      ;; Vertical divider only.  A bottom divider shows up as a light line
      ;; under the modeline with gruber-darker.
      (setq window-divider-default-right-width 1
            window-divider-default-places 'right-only)
      (window-divider-mode 1)

      ;; Key hint popup, similar to which-key.nvim.
      (which-key-mode 1)

      ;;; Doom Modeline

      ;; Stock doom-modeline layout with nerd-icons, a little taller, and
      ;; only the information that is useful at a glance.
      (use-package doom-modeline
        :init
        (doom-modeline-mode 1)
        :custom
        (doom-modeline-height 40)
        (doom-modeline-bar-width 6)
        (doom-modeline-icon t)
        (doom-modeline-major-mode-icon t)
        (doom-modeline-major-mode-color-icon t)
        (doom-modeline-buffer-state-icon t)
        (doom-modeline-buffer-modification-icon t)
        (doom-modeline-buffer-file-name-style 'truncate-upto-project)
        (doom-modeline-buffer-encoding nil)
        (doom-modeline-env-version nil)
        (doom-modeline-minor-modes nil)
        (doom-modeline-enable-word-count nil)
        (doom-modeline-vcs-max-length 24)
        (doom-modeline-percent-position nil)
        (doom-modeline-time-icon nil)
        (doom-modeline-hud nil))

      ;; Mode-line sits on a slightly darker shade of the active theme's
      ;; background, so it reads as a separate bar.
      (defun my/modeline-faces (&rest _)
        (require 'doom-modeline)
        (let ((bg (my/blend-colors "#000000"
                                   (face-attribute 'default :background nil t)
                                   0.25)))
          (when bg
            (set-face-attribute 'mode-line nil :background bg)
            (set-face-attribute 'mode-line-inactive nil
                                :background bg
                                :foreground (face-attribute 'shadow :foreground nil t))))
        (set-face-attribute 'mode-line nil :box nil :overline nil :underline nil)
        (set-face-attribute 'mode-line-inactive nil
                            :box nil :overline nil :underline nil))
      (add-hook 'enable-theme-functions #'my/modeline-faces)
      (my/modeline-faces)

      ;;; Buffer tabs

      (use-package tab-bar
        :ensure nil
        :custom
        (tab-bar-show 1)
        (tab-bar-close-button-show nil)
        (tab-bar-new-button-show nil)
        :config
        (tab-bar-mode 1))

      ;;; Nerd Icons

      (use-package nerd-icons
        :defer t
        :config
        (when (and (display-graphic-p)
                   (not (find-font
                         (font-spec :name nerd-icons-font-family))))
          (nerd-icons-install-fonts t)))

      ;;; Dired / Dirvish

      ;; Refresh files and directories changed from outside Emacs.
      (setq global-auto-revert-non-file-buffers t
            auto-revert-verbose nil)
      (global-auto-revert-mode 1)

      (use-package dired
        :ensure nil
        :custom
        (dired-dwim-target t)
        (dired-kill-when-opening-new-dired-buffer t)
        :hook (dired-mode . dired-hide-details-mode)
        :config
        (setq dired-listing-switches "-alh --group-directories-first"))

      ;; Colour files by type, as in his config.  Faces inherit from theme
      ;; faces so they follow `C-t t'.
      (use-package dired-rainbow
        :after dired
        :config
        (dired-rainbow-define img nil ("gif" "jpg" "jpeg" "png" "webp"))
        (dired-rainbow-define video nil ("mp4" "mkv" "ogv" "avi" "webm"))
        (dired-rainbow-define office nil ("odt" "doc" "docx"))
        (dired-rainbow-define pdf nil ("pdf"))
        (set-face-attribute 'dired-rainbow-img-face nil :inherit 'success)
        (set-face-attribute 'dired-rainbow-office-face nil :inherit 'warning)
        (set-face-attribute 'dired-rainbow-video-face nil
                            :inherit 'font-lock-constant-face)
        (set-face-attribute 'dired-rainbow-pdf-face nil
                            :inherit 'font-lock-keyword-face))

      (use-package dirvish
        :commands dirvish
        :init
        ;; Enabled with Dired, so neither is loaded at startup.
        (with-eval-after-load 'dired
          (dirvish-override-dired-mode))
        :custom
        ;; Free disk space on the right of the header line.
        (dirvish-header-line-format '(:left (path) :right (free-space)))
        (dirvish-default-layout '(0 0 0.4))
        (dirvish-attributes
         '(nerd-icons subtree-state collapse file-time file-size))
        (dirvish-path-separators '(" ~" " /" " > "))
        :bind
        (:map dirvish-mode-map
              ("TAB" . dirvish-subtree-toggle)))

      ;;; Start screen

      ;; With the splash screen inhibited, Emacs opens on *scratch*.
      ;; Reading the history file can wait until Emacs is idle.
      (run-with-idle-timer 1 nil #'recentf-mode 1)

      ;;; Completion

      (use-package savehist
        :ensure nil
        :init
        (savehist-mode 1))

      (use-package ido-completing-read+
        :config
        (ido-mode 1)
        (ido-everywhere 1)
        (ido-ubiquitous-mode 1))

      (use-package smex
        :bind
        (("M-x" . smex)
         ("C-c C-c M-x" . execute-extended-command)))

      (bind-key* "C-b" #'ido-switch-buffer)
      (global-set-key (kbd "C-x C-r") #'recentf-open)

      ;;; Helpful

      (use-package helpful
        :bind
        ("C-c h f" . helpful-callable)
        ("C-c h v" . helpful-variable)
        ("C-c h k" . helpful-key)
        ("C-c h x" . helpful-command)
        ("C-h f"   . helpful-callable)
        ("C-h v"   . helpful-variable)
        ("C-h k"   . helpful-key))

      ;;; Git

      (use-package magit
        :bind ("C-x g" . magit-status))

      ;; Git change indicators in the fringe, refreshed on magit events.
      (use-package diff-hl
        :hook ((prog-mode text-mode conf-mode) . diff-hl-mode)
        :config
        (add-hook 'magit-pre-refresh-hook #'diff-hl-magit-pre-refresh)
        (add-hook 'magit-post-refresh-hook #'diff-hl-magit-post-refresh))

      ;;; Window management

      (bind-keys*
       ("M-<left>"  . windmove-left)
       ("M-<right>" . windmove-right)
       ("M-<up>"    . windmove-up)
       ("M-<down>"  . windmove-down))

      (global-set-key (kbd "C-d") #'kill-whole-line)

      (defun my/kill-buffer-and-close-window ()
        "Kill current buffer and close its window."
        (interactive)
        (let ((win (selected-window)))
          (when (and (kill-buffer (current-buffer))
                     (window-live-p win)
                     (not (one-window-p t)))
            (delete-window win))))

      (bind-key* "M-q" #'my/kill-buffer-and-close-window)

      (windmove-swap-states-default-keybindings '(meta shift))

      (bind-keys*
       ("C-M-<left>"
        . (lambda ()
            (interactive)
            (shrink-window-horizontally 3)))
       ("C-M-<right>"
        . (lambda ()
            (interactive)
            (enlarge-window-horizontally 3)))
       ("C-M-<up>"
        . (lambda ()
            (interactive)
            (enlarge-window 2)))
       ("C-M-<down>"
        . (lambda ()
            (interactive)
            (shrink-window 2))))

      ;;; Compilation

      (add-to-list 'display-buffer-alist
                   '("\\*\\(compilation\\|Warnings\\|Help\\|Flymake.*\\|eldoc.*\\)\\*"
                     (display-buffer-reuse-window
                      display-buffer-in-side-window)
                     (side . bottom)
                     (window-height . 0.28)))

      ;; `compile', `M-!' and friends run their commands through this shell.
      (setq shell-file-name "${pkgs.zsh}/bin/zsh")
      (setq compilation-scroll-output t)
      (global-set-key (kbd "<f5>") #'compile)

      ;;; Terminal

      (use-package eat
        :commands eat
        :custom
        (eat-shell "${pkgs.zsh}/bin/zsh"))

      (defun my/terminal-right ()
        "Open Eat on the right or switch to its existing window."
        (interactive)
        (let* ((buf (get-buffer "*eat*"))
               (win (and buf (get-buffer-window buf))))
          (if win
              (select-window win)
            (select-window
             (split-window-right
              (- (round (* 0.4 (window-total-width))))))
            (if buf
                (switch-to-buffer buf)
              (eat)))))

      (global-set-key (kbd "<f6>") #'my/terminal-right)

      ;;; Completion popup

      (use-package company
        :defer 1
        :custom
        ;; Never pop up on its own.
        (company-idle-delay nil)
        :config
        ;; Tab indents; if the line is already indented, it completes.
        (define-key company-mode-map [remap indent-for-tab-command]
                    #'company-indent-or-complete-common)
        ;; C and C++ modes use their own Tab command.
        (define-key company-mode-map [remap c-indent-line-or-region]
                    #'company-indent-or-complete-common)
        (global-company-mode))

      ;;; LSP

      ;; Servers are found on PATH; zls comes from home.packages above.
      (use-package eglot
        :ensure nil
        :commands (eglot eglot-ensure)
        :hook
        ((c-mode c-ts-mode
          c++-mode c++-ts-mode
          python-mode python-ts-mode
          js-mode js-ts-mode typescript-ts-mode
          rust-ts-mode go-ts-mode
          zig-mode)
         . eglot-ensure)
        :custom
        ;; Shut down the server when its last buffer is killed.
        (eglot-autoshutdown t)
        ;; Don't log protocol messages.
        (eglot-events-buffer-config '(:size 0))
        ;; No highlighting, lenses, inline hints or signature popups.
        (eglot-ignored-server-capabilities
         '(:documentHighlightProvider :codeLensProvider
           :inlayHintProvider :signatureHelpProvider))
        :bind
        (:map eglot-mode-map
              ("C-c r" . eglot-rename)
              ;; Not C-c a, which would hide `org-agenda'.
              ("C-c l" . eglot-code-actions)))

      (use-package eldoc
        :ensure nil
        :custom
        (eldoc-idle-delay 0.2)
        (eldoc-echo-area-use-multiline-p t)
        (eldoc-documentation-strategy
         #'eldoc-documentation-compose)
        :bind
        ("C-c d" . eldoc-doc-buffer))

      ;;; Org

      ;; Mostly taken from FrostyX's dotfiles, minus evil-org.  His hardcoded
      ;; palette is replaced by theme faces so it follows `C-t t'.
      (setq org-directory "~/Org"
            org-startup-folded t
            org-startup-indent t
            org-hide-emphasis-markers t
            org-src-window-setup 'current-window
            org-src-preserve-indentation nil
            org-edit-src-content-indentation 0
            org-log-done 'time
            org-use-fast-todo-selection 'expert
            org-priority-highest 1
            org-priority-lowest 4
            org-priority-default 4
            org-default-notes-file (concat org-directory "/agenda/inbox.org")
            org-todo-keywords
            '((sequence "TODO(t)" "NEXT(n)" "STARTED(s)" "WAITING(w)"
                        "BLOCKED(b)" "|" "DONE(d)" "CANCELLED(c)"))
            org-todo-keyword-faces
            '(("TODO" . error) ("NEXT" . error) ("STARTED" . warning)
              ("WAITING" . font-lock-function-name-face)
              ("BLOCKED" . error) ("DONE" . success) ("CANCELLED" . success))
            org-capture-templates
            '(("t" "Todo" entry (file "~/Org/agenda/todo.org")
               "* TODO %?\n  %i\n")
              ("i" "Inbox" entry (file "~/Org/agenda/inbox.org")
               "* TODO %?\n  %i\n")))

      (global-set-key (kbd "C-c a") #'org-agenda)
      (global-set-key (kbd "C-c c") #'org-capture)

      (use-package org
        :ensure nil
        :defer t
        :config
        (when (file-directory-p "~/Org/agenda/")
          (setq org-agenda-files '("~/Org/agenda/inbox.org"
                                   "~/Org/agenda/todo.org")))
        ;; Grey out completed checklist items.
        (font-lock-add-keywords
         'org-mode
         '(("^[ \t]*\\(?:[-+*]\\|[0-9]+[).]\\)[ \t]+\\(\\(?:\\[@\\(?:start:\\)?[0-9]+\\][ \t]*\\)?\\[\\(?:X\\|\\([0-9]+\\)/\\2\\)\\][^\n]*\n\\)"
            1 'org-headline-done prepend))
         'append)
        ;; Archive into a per-week heading of archive.org.
        (defun my/org-archive-subtree ()
          (interactive)
          (let ((org-archive-location
                 (format-time-string "archive.org::* %Y - Week #%W")))
            (org-archive-subtree)))
        (define-key org-mode-map (kbd "C-c C-x A") #'my/org-archive-subtree))

      ;; Plain, theme-coloured headings in his level order, no bold.
      (defun my/org-faces (&rest _)
        ;; Org's faces only exist once it is loaded.
        (when (featurep 'org)
          (cl-mapc (lambda (n parent)
                     (set-face-attribute (intern (format "org-level-%d" n)) nil
                                         :inherit parent :weight 'normal
                                         :height 1.0))
                   '(1 2 3 4 5 6)
                   '(font-lock-function-name-face font-lock-keyword-face
                     font-lock-type-face font-lock-string-face
                     font-lock-constant-face font-lock-builtin-face))
          (set-face-attribute 'org-headline-done nil :inherit 'shadow)
          (set-face-attribute 'org-tag nil :inherit 'shadow :weight 'normal)))
      (add-hook 'enable-theme-functions #'my/org-faces)
      (with-eval-after-load 'org
        (my/org-faces))

      ;; Table of contents on any heading tagged :TOC:.
      (use-package toc-org
        :hook (org-mode . toc-org-mode))

      (use-package org-fancy-priorities
        :hook (org-mode . org-fancy-priorities-mode)
        :custom
        (org-fancy-priorities-list
         '((?1 . "[TODAY]") (?2 . "[WEEK]") (?3 . "[SOON]") (?4 . "[FUTURE]"))))

      (use-package org-super-agenda
        :after org-agenda
        :config (org-super-agenda-mode 1))

      ;; Within agenda groups, sort by TODO state: NEXT, STARTED, TODO, ...
      (defun my/org-agenda-cmp (a b)
        (let* ((order '("NEXT" "STARTED" "TODO" "WAITING" "BLOCKED" "DONE" "CANCELLED"))
               (pa (or (cl-position (or (get-text-property 1 'todo-state a) "")
                                    order :test #'equal) 99))
               (pb (or (cl-position (or (get-text-property 1 'todo-state b) "")
                                    order :test #'equal) 99)))
          (cond ((< pa pb) -1) ((> pa pb) 1))))
      (setq org-agenda-cmp-user-defined #'my/org-agenda-cmp
            org-agenda-sorting-strategy
            '((agenda user-defined-up habit-down time-up priority-down category-keep)
              (todo user-defined-up todo-state-down priority-down category-keep)
              (tags user-defined-up priority-down category-keep)
              (search user-defined-up category-keep)))

      ;;; File modes

      (use-package nix-mode
        :mode "\\.nix\\'")

      (use-package toml-mode
        :mode "\\.toml\\'")

      (use-package zig-mode
        :mode "\\.zig\\'")

      (use-package yaml-mode
        :mode "\\.ya?ml\\'")

      (use-package markdown-mode
        :mode ("\\.md\\'" . markdown-mode))

      ;;; Discord

      (use-package elcord
        :defer 3
        :config
        (elcord-mode 1))

      ;;; Daemon

      ;; Recompute theme-derived faces once a real window exists.
      (add-hook 'server-after-make-frame-hook
                (lambda ()
                  (my/dirvish-subtle-highlight)
                  (my/modeline-faces)
                  (my/minibuffer-prompt-face)))

      ;;; End init.el
    '';
  };
}
