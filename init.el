;;; init.el --- -*- lexical-binding: t -*-
;;
;; Filename: init.el
;; Description: Initialize M-EMACS
;; Author: Mingde (Matthew) Zeng
;; Copyright (C) 2019 Mingde (Matthew) Zeng
;; Created: Thu Mar 14 10:15:28 2019 (-0400)
;; Version: 3.0
;; URL: https://github.com/MatthewZMD/.emacs.d
;; Keywords: M-EMACS .emacs.d init
;; Compatibility: emacs-version >= 26.1
;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;
;;; Commentary:
;;
;; This is the init.el file for M-EMACS
;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;
;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or (at
;; your option) any later version.
;;
;; This program is distributed in the hope that it will be useful, but
;; WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
;; General Public License for more details.
;;
;; You should have received a copy of the GNU General Public License
;; along with GNU Emacs.  If not, see <https://www.gnu.org/licenses/>.
;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;
;;; Code:

;; CheckVer
(cond ((version< emacs-version "26.1")
       (warn "M-EMACS requires Emacs 26.1 and above!"))
      ((let* ((early-init-f (expand-file-name "early-init.el" user-emacs-directory))
              (early-init-do-not-edit-d (expand-file-name "early-init-do-not-edit/" user-emacs-directory))
              (early-init-do-not-edit-f (expand-file-name "early-init.el" early-init-do-not-edit-d)))
         (and (version< emacs-version "27")
              (or (not (file-exists-p early-init-do-not-edit-f))
                  (file-newer-than-file-p early-init-f early-init-do-not-edit-f)))
         (make-directory early-init-do-not-edit-d t)
         (copy-file early-init-f early-init-do-not-edit-f t t t t)
         (add-to-list 'load-path early-init-do-not-edit-d)
         (require 'early-init))))
;; -CheckVer

;; BetterGC
(defvar better-gc-cons-threshold 134217728 ; 128mb
  "The default value to use for `gc-cons-threshold'.

If you experience freezing, decrease this.  If you experience stuttering, increase this.")

(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold better-gc-cons-threshold)
            (setq file-name-handler-alist file-name-handler-alist-original)
            (makunbound 'file-name-handler-alist-original)))
;; -BetterGC

;; AutoGC
(add-hook 'emacs-startup-hook
          (lambda ()
            (if (boundp 'after-focus-change-function)
                (add-function :after after-focus-change-function
                              (lambda ()
                                (unless (frame-focus-state)
                                  (garbage-collect))))
              (add-hook 'after-focus-change-function 'garbage-collect))
            (defun gc-minibuffer-setup-hook ()
              (setq gc-cons-threshold (* better-gc-cons-threshold 2)))

            (defun gc-minibuffer-exit-hook ()
              (garbage-collect)
              (setq gc-cons-threshold better-gc-cons-threshold))

            (add-hook 'minibuffer-setup-hook #'gc-minibuffer-setup-hook)
            (add-hook 'minibuffer-exit-hook #'gc-minibuffer-exit-hook)))
;; -AutoGC

;; LoadPath
(defun update-to-load-path (folder)
  "Update FOLDER and its subdirectories to `load-path'."
  (let ((base folder))
    (unless (member base load-path)
      (add-to-list 'load-path base))
    (dolist (f (directory-files base))
      (let ((name (concat base "/" f)))
        (when (and (file-directory-p name)
                   (not (equal f ".."))
                   (not (equal f ".")))
          (unless (member base load-path)
            (add-to-list 'load-path name)))))))

(update-to-load-path (expand-file-name "elisp" user-emacs-directory))
;; -LoadPath

;; Constants

(require 'init-const)

;; OptionalModules
;; Load private config first to get list of disabled modules
(defvar my-disabled-modules nil
  "List of modules to skip at startup. Defined in init-private.el if it exists.")

(when (file-exists-p (expand-file-name "init-private.el" user-emacs-directory))
  (load-file (expand-file-name "init-private.el" user-emacs-directory)))

;; Helper function to conditionally load modules
(defun my-load-module (module)
  "Load MODULE unless it's in my-disabled-modules list."
  (if (memq module my-disabled-modules)
      (progn
        ;; Auto-generate enable function for disabled module
        (let* ((module-name (symbol-name module))
               (short-name (replace-regexp-in-string "^init-" "" module-name))
               (enable-fn-name (intern (concat "my/enable-" short-name)))
               (enable-fn-doc (format "Load %s module on-demand." module-name)))
          (unless (fboundp enable-fn-name)
            (defalias enable-fn-name
              `(lambda ()
                 ,enable-fn-doc
                 (interactive)
                 (require ',module)
                 (message "%s loaded!" ,module-name))))))
    ;; Not in disabled list, load normally
    (require module)))

;; Convenience function to load all disabled modules at once
(defun my/enable-all-optional ()
  "Load all currently disabled modules."
  (interactive)
  (if my-disabled-modules
      (progn
        (dolist (module my-disabled-modules)
          (require module))
        (message "Loaded %d optional modules: %s"
                 (length my-disabled-modules)
                 (mapconcat #'symbol-name my-disabled-modules ", ")))
    (message "No disabled modules configured.")))
;; -OptionalModules

;; Packages

;; Package Management
(require 'init-package)

;; Global Functionalities
(my-load-module 'init-global-config)

(my-load-module 'init-func)

(my-load-module 'init-search)

(my-load-module 'init-crux)

(my-load-module 'init-avy)

(my-load-module 'init-winner)

(my-load-module 'init-which-key)

(my-load-module 'init-popup-kill-ring)

(my-load-module 'init-undo-tree)

(my-load-module 'init-discover-my-major)

(my-load-module 'init-ace-window)

(my-load-module 'init-shell)

(my-load-module 'init-dired)

(my-load-module 'init-buffer)

;; UI Enhancements
(my-load-module 'init-ui-config)

(my-load-module 'init-theme)

(my-load-module 'init-dashboard)

;; (my-load-module 'init-fonts)  ; Keep commented - not needed by default

(my-load-module 'init-scroll)

;; General Programming
(my-load-module 'init-magit)

(my-load-module 'init-projectile)

(my-load-module 'init-yasnippet)

(my-load-module 'init-syntax)

(my-load-module 'init-dumb-jump)

(my-load-module 'init-parens)

(my-load-module 'init-indent)

(my-load-module 'init-quickrun)

(my-load-module 'init-format)

(my-load-module 'init-comment)

(my-load-module 'init-edit)

(my-load-module 'init-header)

(my-load-module 'init-ein)

(my-load-module 'init-lsp)

(my-load-module 'init-company)

;; Programming
(my-load-module 'init-java)

(my-load-module 'init-cc)

(my-load-module 'init-python)

(my-load-module 'init-haskell)

(my-load-module 'init-ess)

(my-load-module 'init-latex)

(my-load-module 'init-buildsystem)

;; Web Development
(my-load-module 'init-webdev)

;; Office
(my-load-module 'init-org)

(my-load-module 'init-pdf)

;; Internet
;; (my-load-module 'init-eaf)  ; Keep commented - has external dependencies

(my-load-module 'init-erc)

;; (my-load-module 'init-mu4e)  ; Keep commented - requires mu/mu4e installation

(my-load-module 'init-tramp)

(my-load-module 'init-leetcode)

(my-load-module 'init-debbugs)

(my-load-module 'init-hackernews)

(my-load-module 'init-eww)

;; Miscellaneous
(my-load-module 'init-chinese)

(my-load-module 'init-games)

(my-load-module 'init-epaint)

(my-load-module 'init-zone)

;; Note: init-private.el is already loaded earlier (before OptionalModules section)

(provide 'init)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; init.el ends here
