# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Is

M-EMACS is a modular GNU Emacs configuration (requires Emacs 26.1+, recommends 29+). It is not a compiled project — there is no build step. Changes take effect on the next Emacs startup (or via `M-x eval-buffer` / `M-x load-file` for live reload).

## Architecture

### Initialization Chain

```
early-init.el  →  init.el  →  elisp/init-*.el (modules)
```

- **`early-init.el`** — Runs before UI init: disables `package.el`, cranks up GC threshold, strips toolbars/scrollbars.
- **`init.el`** — Main entry point. Adds `elisp/` to `load-path`, then `require`s each module in dependency order.
- **`elisp/init-*.el`** — One file per concern. Each file ends with `(provide 'init-<name>)`.

### Key Modules

| File | Purpose |
|------|---------|
| `init-const.el` | System detection constants (`*sys/linux*`, `python-p`, `clangd-p`, etc.) |
| `init-package.el` | Bootstraps `straight.el` + `use-package`; all packages use `straight` by default |
| `init-global-config.el` | Keybindings, UTF-8, history, misc global settings |
| `init-complete.el` | LSP via `lsp-bridge` (not lsp-mode/eglot); completion via `orderless` |
| `init-llm.el` | AI tools: `aidermacs`, `emigo`, `gptel` |
| `init-org.el` | Org-mode, org-roam, export backends |

### Package Management

Uses **`straight.el`** (not `package.el`). `package-enable-at-startup` is explicitly set to `nil`. All `use-package` declarations use straight by default (`straight-use-package-by-default t`).

To add a package from MELPA:
```elisp
(use-package some-package)
```

To pin to a GitHub repo:
```elisp
(use-package some-package
  :straight (:host github :repo "user/repo" :files ("*.el")))
```

### Private Customization

Create `~/.emacs.d/init-private.el` for machine-specific settings (user info, API keys, etc.). It is loaded automatically at the end of `init.el` if it exists and should be gitignored.

### README Generation

`init.org` is the documentation source. `README.md` is generated from it via `M-x org-gfm-export-to-markdown`. The `.org` file does **not** contain the config code — it references sections from the `elisp/` files. The canonical config lives in `elisp/init-*.el`.

## Editing Conventions

- All files use `;;; lexical-binding: t` at the top.
- Module files follow the pattern: GPL header → `;;; Code:` → config blocks with `;;TagName` / `;; -TagName` markers → `(provide 'init-<name>)`.
- Tag markers (e.g., `;;TagName` ... `;; -TagName`) are used for `org-babel` block extraction into the README — preserve this style when adding new config blocks.
- `init-const.el` constants are used as guards in other modules via `eval-when-compile (require 'init-const)`.

## LSP Setup

- **LSP client**: `lsp-bridge` (Python-based, not lsp-mode or eglot)
- **Python**: `pyright`
- **C/C++**: `ccls` (requires `clangd-p` constant to be true)
- Key bindings: `M-.` find-def, `M-,` return, `M-i` docs, `C-M-.` peek

## LLM Tools

- **aidermacs**: requires `aider` CLI in PATH; bound to `C-z a`
- **emigo**: uses `OPENROUTER_API_KEY` env var; starts process automatically
- **gptel**: general-purpose LLM client
