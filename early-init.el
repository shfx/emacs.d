;;; -*- lexical-binding: t -*-

;; See the summary to learn more
;; https://www.gnu.org/software/emacs/manual/html_node/elisp/Startup-Summary.html

;; Compile optiomisation from https://www.jamescherti.com/compiling-emacs/

;; These flags are for the Linux x86_64 Ryzen workstation.  Do not pass
;; GNU/Linux linker flags or a Zen 5 instruction target to the macOS build.

(setenv "MACOSX_DEPLOYMENT_TARGET" "27.0")

(when (and (eq system-type 'gnu/linux)
        (string-match-p "x86_64" system-configuration))
  (setq native-comp-compiler-options
    '("-O2" "-march=znver5" "-g0"))
  (setq native-comp-driver-options
    '("-Wl,-z,pack-relative-relocs"
       "-Wl,-O2"
       "-Wl,--as-needed")))

;; Put eln cache files in ./var dir

(when (fboundp 'startup-redirect-eln-cache)
  (startup-redirect-eln-cache
   (convert-standard-filename
    (expand-file-name  "var/eln-cache/" user-emacs-directory))))

(setopt native-comp-async-report-warnings-errors 'silent)
;; Make native compilation happens asynchronously
(setopt native-comp-jit-compilation t)

;; We use elpaca so we need to disable package.el initialization

(setq package-enable-at-startup nil)

(setq server-socket-dir "~/.emacs.d/sockets")

;; Select default encoding

(set-language-environment "UTF-8")

;; Byte compile

(setopt load-prefer-newer t)

;; Make emacs less verbose

(setopt byte-compile-verbose nil)
(setopt warning-minimum-level :error)
(setopt warning-suppress-log-types '((comp) (bytecomp)))

;; set custom variable should be done by setopt but
;; byte-compile-warnings does not allow not keyword
;; (setopt byte-compile-warnings '(not obsolete))
(setq byte-compile-warnings '(not obsolete))

;; Speed & optimization

(setopt auto-mode-case-fold nil)
(setopt bidi-inhibit-bpa t)
(setopt inhibit-default-init t)
(setopt inhibit-x-resources t)
(setopt read-process-output-max (* 4 1024 1024))

(setq bidi-display-reordering 'left-to-right)
(setq bidi-paragraph-direction 'left-to-right)
(setq site-run-file nil)

;; Preferences

(setopt default-input-method nil)
(setopt frame-inhibit-implied-resize t)
(setopt frame-resize-pixelwise t)
(setopt inhibit-splash-screen t)
(setopt inhibit-startup-buffer-menu t)
(setopt inhibit-startup-screen t)
(setopt initial-buffer-choice nil)
(setopt initial-major-mode 'fundamental-mode)
(setopt initial-scratch-message nil)
(setopt use-dialog-box nil)
(setopt use-file-dialog nil)

;; Disable GC before while we load rest of the config

(defvar my/pre-init-file-name-handler-alist file-name-handler-alist)
(defvar my/pre-init-gc-cons-threshold 100000000) ;; or gc-cons-threshold
(defvar my/pre-init-gc-cons-percentage gc-cons-percentage)

(setq file-name-handler-alist nil
      gc-cons-threshold most-positive-fixnum
      gc-cons-percentage 0.6)

(defun my/restore-pre-init-settings ()
  "Restore some values previously savet in early-init.el"
  (setq file-name-handler-alist my/pre-init-file-name-handler-alist
        gc-cons-threshold my/pre-init-gc-cons-threshold
        gc-cons-percentage my/pre-init-gc-cons-percentage)
  (message "Restore previous GC threshold and file-name-handler-alist values"))

(add-hook 'after-init-hook #'my/restore-pre-init-settings)

;; Set default-frame-alist before init.el

(modify-all-frames-parameters
 '((menu-bar-lines . 0)
   (tool-bar-lines . 0)
   (vertical-scroll-bars . nil)
   (horizontal-scroll-bars . nil)
   (background-mode . dark)
   (alpha-background . 95)
   (fullscreen . maximized)))

(when (eq system-type 'darwin)
  (modify-all-frames-parameters
   '((ns-transparent-titlebar . t)
     (ns-appearance . dark))))
