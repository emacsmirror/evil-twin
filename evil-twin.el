;;; evil-twin.el --- Evil-state-aware key chords -*- lexical-binding: t; -*-

;; Author: teeann
;; Maintainer: teeann
;; Version: 0.1.0
;; Package-Requires: ((emacs "25.1") (key-chord "0.6") (evil "1.0.0"))
;; Keywords: convenience, evil, keyboard, chord
;; URL: https://github.com/teeann/evil-twin

;; This file is not part of GNU Emacs.

;; SPDX-License-Identifier: GPL-3.0-or-later

;;; Commentary:

;; The evil twin of your keyboard: two keys, struck as one, do a single
;; deed.  `evil-twin' marries `key-chord' to `evil' the right way.
;;
;; The usual way people combine key-chord with evil is to globally toggle
;; `key-chord-mode' on and off from evil state-change hooks (disable it in
;; insert/emacs state, re-enable it in normal state).  That approach is
;; fragile: `key-chord-mode' is a *global* mode, but state-change hooks fire
;; per buffer and only on an actual state *transition*.  Switch to a buffer
;; that is already in normal state (no transition) after key-chord was
;; disabled elsewhere, and it stays disabled -- chords silently stop working.
;;
;; This package takes the opposite, simpler approach: `key-chord-mode' stays
;; on at all times, and chords are bound directly into evil's per-state
;; keymaps.  key-chord only ever intercepts a keypress when a chord is bound
;; in the *currently active* keymaps, so:
;;
;;   - a chord fires only in the evil states you bound it to;
;;   - in every other state (e.g. insert) key-chord adds ZERO latency,
;;     because no chord starts with those keys there;
;;   - nothing depends on state-transition hooks, so nothing gets "stuck".
;;
;; Usage:
;;
;;   (require 'evil-twin)
;;   (evil-twin-mode 1)
;;   (evil-twin-define "fj" #'previous-buffer)
;;   (evil-twin-define "fl" #'next-buffer)
;;   ;; restrict to specific states:
;;   (evil-twin-define "gc" #'evil-commentary '(normal visual))
;;   ;; or summon a whole brood of twins at once:
;;   (evil-twin-define-many
;;    '(("ow" . delete-other-windows)
;;      ("sl" . split-window-right)))
;;
;; By default chords are bound in `evil-twin-default-states', which is the
;; normal and motion states -- the same states most evil navigation commands
;; live in.

;;; Code:

(require 'key-chord)
(require 'evil)

(defgroup evil-twin nil
  "Evil-state-aware key chords."
  :group 'evil
  :prefix "evil-twin-")

(defcustom evil-twin-default-states '(normal motion)
  "Evil states in which `evil-twin-define' binds chords by default.
Each element is an evil state symbol such as `normal', `motion',
`visual', `insert', `operator', `replace' or `emacs'."
  :type '(repeat symbol)
  :group 'evil-twin)

(defun evil-twin--state-map (state)
  "Return the evil keymap for STATE, or signal an error if none exists."
  (let ((sym (intern (format "evil-%s-state-map" state))))
    (if (and (boundp sym) (keymapp (symbol-value sym)))
        (symbol-value sym)
      (error "evil-twin: no evil state map for `%s'" state))))

;;;###autoload
(defun evil-twin-define (key command &optional states)
  "Bind the two-key chord KEY to COMMAND in evil STATES.

KEY is a two-character string (e.g. \"fj\").  COMMAND is an
interactive command, a string, or nil to remove the chord.

STATES is a list of evil state symbols; it defaults to
`evil-twin-default-states'.  The chord is bound into each state's
keymap, so it only ever fires while evil is in one of those
states and adds no latency in any other state."
  (dolist (state (or states evil-twin-default-states))
    (key-chord-define (evil-twin--state-map state) key command)))

;;;###autoload
(defun evil-twin-unset (key &optional states)
  "Remove the two-key chord KEY from evil STATES.
STATES defaults to `evil-twin-default-states'."
  (evil-twin-define key nil states))

;;;###autoload
(defun evil-twin-define-many (bindings &optional states)
  "Bind many chords at once in evil STATES.
BINDINGS is an alist of (KEY . COMMAND) pairs, each bound as by
`evil-twin-define'.  STATES defaults to `evil-twin-default-states'."
  (pcase-dolist (`(,key . ,command) bindings)
    (evil-twin-define key command states)))

;;;###autoload
(define-minor-mode evil-twin-mode
  "Global minor mode enabling evil-state-aware key chords.

Enabling this mode simply turns on `key-chord-mode' (and disabling
it turns `key-chord-mode' back off).  Chords are scoped by the
evil state keymaps they are bound into, so there is no need to
toggle `key-chord-mode' as you move between evil states."
  :global t
  :group 'evil-twin
  (if evil-twin-mode
      (unless key-chord-mode (key-chord-mode 1))
    (when key-chord-mode (key-chord-mode -1))))

(provide 'evil-twin)

;; Local Variables:
;; indent-tabs-mode: nil
;; End:
;;; evil-twin.el ends here
