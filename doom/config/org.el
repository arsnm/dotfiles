;;; doom/config/org.el -*- lexical-binding: t; -*-

(defvar my/is-wsl (not (null (getenv "WSL_DISTRO_NAME"))))

(defvar my/org-profiles
  '((personal . "~/org")
    (work     . "~/org-work"))
  "Available Org workspaces.")

(defvar my/org-current-profile (if my/is-wsl 'work 'personal))

(defun my/org-apply-profile (profile)
  "Apply Org paths for PROFILE ('personal or 'work)."
  (let ((dir (alist-get profile my/org-profiles)))
    (setq my/org-current-profile profile
          org-directory dir
          org-default-notes-file (expand-file-name "inbox.org" dir)
          org-agenda-files (list dir)
          org-refile-targets `((, (expand-file-name "notes.org" dir) :maxlevel . 2)))))

;; Set initial paths before org loads
(my/org-apply-profile my/org-current-profile)

(defun my/org-switch-profile ()
  "Interactively switch between personal, work, or combined agenda."
  (interactive)
  (let* ((choice (completing-read
                  (format "Org profile (current: %s): " my/org-current-profile)
                  '("personal" "work" "both-agenda") nil t)))
    (pcase choice
      ("both-agenda"
       (setq org-agenda-files (mapcar #'cdr my/org-profiles))
       (message "Org Agenda now shows BOTH personal and work (capture remains: %s)"
                my/org-current-profile))
      (_
       (my/org-apply-profile (intern choice))
       (message "Switched Org profile to: %s (%s)" choice org-directory)))))

(map! :leader
      :desc "Switch Org profile" "o P" #'my/org-switch-profile)

(after! org
  (setq org-refile-use-outline-path 'file
        org-outline-path-complete-in-steps nil
        org-log-done 'time
        org-capture-templates
        '(("t" "Todo" entry (file org-default-notes-file)
           "* TODO %?\n%U\n")
          ("n" "Note" entry (file org-default-notes-file)
           "* %?\n%U\n"))))

(global-auto-revert-mode 1)
(when my/is-wsl
  (setq auto-revert-use-notify nil
        auto-revert-interval 5))
