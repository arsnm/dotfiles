;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
;; (setq user-full-name "John Doe"
;;       user-mail-address "john@doe.com")

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
(setq
 doom-font
 (font-spec :family "Iosevka Nerd Font Mono" :size 20 :weight 'semi-light)
 doom-variable-pitch-font
 (font-spec :family "Iosevka Nerd Font Propo" :size 19)
 ;; Use a dedicated symbol font so icons don't inherit Iosevka's narrow cell
 ;; metrics
 doom-symbol-font
 (font-spec :family "Symbols Nerd Font Mono" :size 18)
 doom-emoji-font
 (font-spec :family "Noto Color Emoji" :size 16))

;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setq doom-theme 'gruber-darker)
(custom-theme-set-faces! 'gruber-darker
  ;; typst inline/block code
  '(typst-ts-markup-rawspan-blob-face :inherit font-lock-string-face)

  '(markdown-inline-code-face :inherit font-lock-string-face)

  '(org-code :inherit font-lock-string-face)

  '(org-verbatim :inherit font-lock-string-face))

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type 'relative)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")


;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `with-eval-after-load' block, otherwise Doom's defaults may override your
;; settings. E.g.
;;
;;   (with-eval-after-load 'PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look them up).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.


(after! whitespace
  (setq whitespace-style
        (delq 'lines
              (delq 'lines-tail
                    (delq 'newline
                          (delq 'newline-mark whitespace-style))))))

(global-whitespace-mode 1)

(use-package! rainbow-mode
  :defer t
  :commands (rainbow-mode))

(use-package! drag-stuff
  :defer t
  :init
  (map! :v "J" #'drag-stuff-down
        :v "K" #'drag-stuff-up))

(setenv "SSH_AUTH_SOCK" (expand-file-name "~/.ssh/agent.sock"))

(load! "config/lsp")

;; Fill-column indicator
(add-hook! '(prog-mode-hook text-mode-hook conf-mode-hook)
           #'display-fill-column-indicator-mode)

;; Python formatter (ruff)
(with-eval-after-load 'python
  (set-formatter! 'ruff :modes '(python-mode python-ts-mode)))

;; Rust
(add-hook 'rust-mode-hook (lambda () (setq-local fill-column 100)))
(setq-hook! '(rust-mode-hook rust-ts-mode-hook)
  +format-with-lsp t)

;; Dictionaries / Spell Checking
(setq ispell-dictionary "en"
      ispell-personal-dictionary (expand-file-name "dict/en.pws" doom-user-dir))
(after! spell-fu
  (setq spell-fu-word-regexp
        (rx (or (: (one-or-more (in "a-zA-ZàâäéèêëîïôöùûüÿçœæÀÂÄÉÈÊËÎÏÔÖÙÛÜŸÇŒÆ"))
                   (zero-or-more (in "'’")
                                 (one-or-more (in "a-zA-ZàâäéèêëîïôöùûüÿçœæÀÂÄÉÈÊËÎÏÔÖÙÛÜŸÇŒÆ"))))
                (: (one-or-more (in "a-zA-ZàâäéèêëîïôöùûüÿçœæÀÂÄÉÈÊËÎÏÔÖÙÛÜŸÇŒÆ"))))))
  (add-hook! 'spell-fu-mode-hook :append
    (defun +spell-add-french-h ()
      (spell-fu-dictionary-add (spell-fu-get-ispell-dictionary "fr"))
      (spell-fu-dictionary-add
       (spell-fu-get-personal-dictionary
        "fr-personal" (expand-file-name "dict/fr.pws" doom-user-dir))))))

;; Org setup (work/personal).
(load! "config/org")

;; WSL
(when (getenv "WSL_DISTRO_NAME")
  (remove-hook 'tty-setup-hook #'global-kkp-mode)
  (setq xterm-extra-capabilities nil))
