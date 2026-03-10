# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

This is **M-EMACS**, a highly modular GNU Emacs configuration distribution based on the original [MatthewZMD/.emacs.d](https://github.com/MatthewZMD/.emacs.d). The configuration is split into many small, focused elisp files in the `elisp/` directory, each handling a specific aspect of Emacs functionality.

**Minimum version**: Emacs 26.1, but Emacs 27+ is recommended for `early-init.el` support.

## Architecture

### Core Structure

- **`init.el`**: Main entry point that orchestrates loading of all configuration modules
- **`early-init.el`**: Pre-initialization file (Emacs 27+) that:
  - Defers garbage collection during startup (`gc-cons-threshold` set to 100MB)
  - Disables `package-enable-at-startup` for manual package management
  - Clears `file-name-handler-alist` for faster startup
  - Disables unnecessary UI elements (menu-bar, tool-bar, scroll-bars)
- **`elisp/`**: Modular configuration files, each prefixed with `init-`
- **`site-elisp/`**: Third-party packages not available on MELPA (git submodules)
- **`snippets/`**: YASnippet templates organized by major mode
- **`init-private.el`**: Optional user-specific settings (not tracked in git)

### Configuration Loading Order

1. `early-init.el` (Emacs 27+) - or loaded manually for Emacs 26
2. `init.el` loads modules in this sequence:
   - Constants and user info (`init-const.el`)
   - Package management (`init-package.el`)
   - Global functionalities (search, navigation, buffer management)
   - UI enhancements (theme, modeline, dashboard)
   - General programming (LSP, magit, projectile, company)
   - Language-specific configs (java, cc, python, haskell, ess, latex, webdev)
   - Office tools (org, pdf)
   - Internet features (erc, tramp, leetcode, eww)
   - Miscellaneous (chinese input, games)
   - `init-private.el` (if exists)

### Key Architectural Patterns

**Modular Design**: Each `elisp/init-*.el` file is self-contained with:
- File header with metadata (filename, description, author, compatibility)
- `use-package` declarations for package configuration
- Custom functions and keybindings
- `(provide 'init-<name>)` at the end

**Constants System** (`init-const.el`):
- Platform detection: `*sys/win32*`, `*sys/linux*`, `*sys/mac*`
- Tool availability checks: `python-p`, `pip-p`, `clangd-p`, `eaf-env-p`
- Use these constants for conditional configuration

**Load Path Management**: `update-to-load-path` function in `init.el` recursively adds `elisp/` and its subdirectories to load path.

**Garbage Collection Strategy**:
- Set to 100MB during startup for speed
- Restored to 128MB (`better-gc-cons-threshold`) after startup
- Auto-triggered when Emacs loses focus
- Temporarily increased during minibuffer usage

## Package Management

Uses `use-package` with packages from MELPA, GNU ELPA, and CSELPA.

- Packages installed to: `~/.emacs.d/elpa/`
- Auto-update enabled via `auto-package-update` (weekly by default)
- Non-MELPA packages in `site-elisp/` as git submodules

**Installing new packages**: Add `use-package` declaration in appropriate `elisp/init-*.el` file with `:ensure t` (set globally by default).

**Updating submodules**: `git submodule update --recursive --remote`

## Common Development Tasks

### Testing Configuration Changes

Restart Emacs to test changes:
```bash
emacs -q -l ~/.emacs.d/init.el  # Test without other customizations
emacs --debug-init              # Debug initialization errors
```

### Working with Elisp Files

- Each `elisp/init-*.el` file can be edited independently
- After modifying a file, reload with: `M-x load-file RET elisp/init-<name>.el RET`
- Or restart Emacs to load all changes

### Language Server Protocol (LSP)

Configured in `elisp/init-lsp.el`:
- Uses `lsp-mode` with language-specific servers
- Keymap prefix: `C-x l`
- Flycheck preferred over Flymake
- File watchers disabled by default for performance

Language-specific LSP configs:
- **C/C++**: `init-cc.el` (requires clangd)
- **Java**: `init-java.el` (uses lsp-java)
- **Python**: `init-python.el` (uses lsp-pyright or similar)
- **Haskell**: `init-haskell.el`
- **Web**: `init-webdev.el` (JavaScript/TypeScript)

### Key Tools and Their Configs

- **Git**: `init-magit.el` - Magit for version control
- **Project management**: `init-projectile.el` - Projectile for project navigation
- **Completion**: `init-company.el` - Company mode for auto-completion
- **Search**: `init-search.el` - Ivy/Counsel/Swiper ecosystem
- **Navigation**: `init-avy.el`, `init-dumb-jump.el`
- **Code formatting**: `init-format.el` - Format-all integration
- **Snippets**: `init-yasnippet.el` - YASnippet configuration
- **Terminal**: `init-shell.el` - Shell and terminal integrations

### Custom Site Packages

Third-party packages in `site-elisp/` (as git submodules):
- `awesome-pair` - Structured editing
- `color-rg` - Advanced ripgrep integration
- `epaint` - Drawing tool
- `leetcode.el` - LeetCode integration
- `header2` - File header management
- And others...

These are loaded automatically via load-path updates.

## Customization

**User-specific settings**: Create `init-private.el` in the root directory for personal customizations that won't be tracked by git.

**Disabling modules**: Comment out `(require 'init-<module>)` lines in `init.el`.

**Font configuration**: See `elisp/init-fonts.el` (currently commented out in init.el).

**Theme**: Configured in `elisp/init-theme.el` (uses Doom themes by default).

## Optional Module System

This configuration includes a flexible system for disabling modules at startup while keeping them available on-demand.

**Configuration**: Edit `init-private.el` and modify the `my-disabled-modules` list:

```elisp
(setq my-disabled-modules
      '(init-haskell      ; Disable Haskell at startup
        init-latex        ; Disable LaTeX at startup
        init-games        ; Disable games at startup
        ;; Add any init-* module here
        ))
```

**Usage**: Disabled modules auto-generate `my/enable-<name>` commands:
- `M-x my/enable-haskell` - Load Haskell environment
- `M-x my/enable-latex` - Load LaTeX environment
- `M-x my/enable-games` - Load games
- `M-x my/enable-all-optional` - Load all disabled modules at once

**How it works**:
- `init.el` calls `(my-load-module 'init-xxx)` for all modules
- If module is in `my-disabled-modules`, it's skipped and an enable function is created
- If module is NOT in the list, it loads normally at startup
- No code changes needed - just edit the list

**Benefits**:
- Faster startup by skipping unused modules
- Keep packages installed but not loaded
- Enable features only when needed
- User-friendly configuration

## Important Notes

- User info is set in `init-const.el` - update `user-full-name` and `user-mail-address`
- Custom variables saved to `custom-set-variables.el`, not `init.el`
- Backup files stored in `.backup/` directory
- The extensive README.org/README.md contains detailed documentation for every configuration aspect
- `init-private.el` is gitignored - perfect for personal customizations
- This is a living configuration - modules can be enabled/disabled as needed
