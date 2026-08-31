# evil-twin

[![MELPA](https://melpa.org/packages/evil-twin-badge.svg)](https://melpa.org/#/evil-twin)
[![MELPA Stable](https://stable.melpa.org/packages/evil-twin-badge.svg)](https://stable.melpa.org/#/evil-twin)

> The evil twin of your keyboard: two keys, struck as one, do a single deed.

`evil-twin` marries [key-chord](https://github.com/emacsorphanage/key-chord)
to [evil](https://github.com/emacs-evil/evil) the right way. Press two keys at
the same time while in evil **normal** or **motion** state and run a command —
`fj` to go to the previous buffer, `fl` to the next, and so on.

## Motivation

Modern evil setups — [Doom Emacs](https://github.com/doomemacs/doomemacs),
[Spacemacs](https://www.spacemacs.org/), and hand-rolled leader configs — lean
heavily on long, multi-key sequences for everyday actions. Switching buffers is
a good example:

| Action | Doom / Spacemacs leader | unimpaired-style | **evil-twin** |
|-----------------|-------------------------|------------------|---------------|
| Next buffer     | `SPC b n`               | `] b`            | `fl` (chord)  |
| Previous buffer | `SPC b p`               | `[ b`            | `fj` (chord)  |

Those leader sequences are discoverable and mnemonic, but they cost three
keystrokes through a prefix map for something you do hundreds of times a day.
A **key chord** — two keys pressed together — collapses that to a single,
instantaneous motion, without giving up a single character of your normal-state
keymap.

`evil-twin` is the small amount of glue that makes key chords behave sanely
under evil.

## Why not just use key-chord with evil directly?

The common recipe is to turn `key-chord-mode` on and off from evil
state-change hooks: disable it in insert/emacs state (so chords don't fire
while you type prose), re-enable it in normal state.

That approach is fragile. `key-chord-mode` is a **global** mode, but
state-change hooks fire **per buffer** and only on an actual state
**transition**. So:

1. You type in buffer B (insert state) → a hook turns `key-chord-mode` off
   *globally*.
2. You switch to buffer A, which is *already* in normal state → **no
   transition happens**, so no hook re-enables it.
3. Chords are now silently dead in buffer A even though you're in normal state.

`evil-twin` sidesteps this entirely. It leaves `key-chord-mode` **on at all
times** and binds chords directly into evil's per-state keymaps. key-chord only
intercepts a keypress when a chord is bound in the *currently active* keymaps,
which means:

- a chord fires **only** in the evil states you bound it to;
- in every other state (e.g. insert) key-chord adds **zero** latency, because
  no chord starts with those keys there;
- nothing depends on state-transition hooks, so nothing ever gets stuck.

## Installation

`evil-twin` requires `key-chord` and `evil`.

### MELPA (recommended)

```elisp
(use-package evil-twin
  :after evil
  :config
  (evil-twin-mode 1)
  (evil-twin-define "fj" #'previous-buffer)
  (evil-twin-define "fl" #'next-buffer))
```

### straight.el

```elisp
(use-package evil-twin
  :straight (:host github :repo "teeann/evil-twin")
  :after evil
  :config
  (evil-twin-mode 1))
```

### Doom Emacs

In `packages.el`:

```elisp
(package! evil-twin
  :recipe (:host github :repo "teeann/evil-twin"))
```

In `config.el`:

```elisp
(use-package! evil-twin
  :hook (emacs-startup . evil-twin-mode)
  :config
  (evil-twin-define-many
   '(("fl" . next-buffer)
     ("fj" . previous-buffer)
     ("ow" . delete-other-windows)
     ("sl" . split-window-right))))
```

### Manual

Clone the repo, put `evil-twin.el` on your `load-path`, then `(require
'evil-twin)`.

## Usage

Enable the global mode once:

```elisp
(evil-twin-mode 1)
```

Then define chords:

```elisp
;; single chord (bound in normal + motion state by default)
(evil-twin-define "fj" #'previous-buffer)

;; restrict a chord to specific evil states
(evil-twin-define "gc" #'evil-commentary '(normal visual))

;; summon a whole brood of twins at once
(evil-twin-define-many
 '(("fl" . next-buffer)
   ("fj" . previous-buffer)
   ("ow" . delete-other-windows)
   ("sl" . split-window-right)))

;; remove a chord
(evil-twin-unset "fj")
```

## API

| Symbol | Description |
|--------|-------------|
| `evil-twin-mode` | Global minor mode. Enabling it turns on `key-chord-mode`; disabling it turns it back off. |
| `evil-twin-define` `KEY COMMAND &optional STATES` | Bind the two-character chord `KEY` to `COMMAND` in evil `STATES`. |
| `evil-twin-unset` `KEY &optional STATES` | Remove the chord `KEY` from evil `STATES`. |
| `evil-twin-define-many` `BINDINGS &optional STATES` | Bind an alist of `(KEY . COMMAND)` pairs at once. |
| `evil-twin-default-states` | The states used when `STATES` is omitted. Defaults to `(normal motion)`. |

`STATES` is a list of evil state symbols: `normal`, `motion`, `visual`,
`insert`, `operator`, `replace`, or `emacs`.

## Tips & caveats

- **Pick chord keys that don't collide with common commands.** If a chord
  starts with a key that is itself a frequent normal-state command (e.g. `d`
  for delete, `o` for open-line, `s` for substitute/snipe), every press of that
  key waits `key-chord-two-keys-delay` (default 0.1s) to see whether a chord
  follows. Prefixes like `f`, `g`, `x`, `z` tend to feel snappier.
- **Same-key chords** (e.g. `jj`) are supported by key-chord and use
  `key-chord-one-key-delay`; see the key-chord docs.
- **Tune the timing** with `key-chord-two-keys-delay` and
  `key-chord-one-key-delay` if chords feel too eager or too sluggish.

## Acknowledgements

Built on David Andersson's [key-chord](https://github.com/emacsorphanage/key-chord)
and the [evil](https://github.com/emacs-evil/evil) project.

## License

GPL-3.0-or-later. See [LICENSE](LICENSE).
