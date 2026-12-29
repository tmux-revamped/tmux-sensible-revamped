# Changelog

## [3.1.3](https://github.com/tmux-revamped/tmux-sensible-revamped/compare/v3.1.2...v3.1.3) (2026-12-29)

### Bug Fixes

* **ci:** keep node_modules out of coverage gate ([e0379fd](https://github.com/tmux-revamped/tmux-sensible-revamped/commit/e0379fd018af75cb8c469bca6edbe61923f9cf20))
* offer no file after a fish option's value ([551d506](https://github.com/tmux-revamped/tmux-sensible-revamped/commit/551d50692273aba91dd38ace611ed2f756ad6253))

## [3.1.2](https://github.com/tmux-revamped/tmux-sensible-revamped/compare/v3.1.1...v3.1.2) (2026-12-15)

### Bug Fixes

* keep an empty plan argument as one argument ([a018dcd](https://github.com/tmux-revamped/tmux-sensible-revamped/commit/a018dcd4db66f810ff644b7cdc6cbf2cf3f85279))

## [3.1.1](https://github.com/tmux-revamped/tmux-sensible-revamped/compare/v3.1.0...v3.1.1) (2026-12-01)

### Bug Fixes

* meet the family's lint and test rules ([8c4053e](https://github.com/tmux-revamped/tmux-sensible-revamped/commit/8c4053e10b3fb2e5af254c0d84a82681f46dab7a))

## [3.1.0](https://github.com/tmux-revamped/tmux-sensible-revamped/compare/v3.0.0...v3.1.0) (2026-11-19)

### Bug Fixes

* fold a table wider than the terminal ([77e30b0](https://github.com/tmux-revamped/tmux-sensible-revamped/commit/77e30b070aa3c06866f98129b795a3e6c5bb1041))
* read the grep of macOS as bsd in doctor ([d84d656](https://github.com/tmux-revamped/tmux-sensible-revamped/commit/d84d65687898d8da9ca6732bb6302a4d42a5bf7c))
* stop a recording that hangs ([e5e8238](https://github.com/tmux-revamped/tmux-sensible-revamped/commit/e5e8238e91ed9c198bb58da20667fffadec018ac))

### Features

* name unknown setting values in doctor ([d0c5659](https://github.com/tmux-revamped/tmux-sensible-revamped/commit/d0c56596ba672161db01d34f69c79541c57285cc))

## [3.0.0](https://github.com/tmux-revamped/tmux-sensible-revamped/compare/v2.0.1...v3.0.0) (2026-11-18)

* feat!: rewrite the plugin in POSIX sh ([d295755](https://github.com/tmux-revamped/tmux-sensible-revamped/commit/d2957559423c27bf60ce92163c4641a3e4c19290))

### BREAKING CHANGES

* the script moved from src/sensible.sh to
bin/sensible-revamped. The SENSIBLE_DRY_RUN variable is replaced by the
command sensible-revamped list, and the --resize-sync option by the
command resize-sync. The terminal is read from the environment the tmux
server started in. bash is no longer required. A tmux option set to
nothing now means its default, where it used to stay empty.

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [2.0.1] - 2026-11-16

### Fixed

* `extended-keys on`, and `extended-keys-format csi-u` on tmux 3.5 and
  later, are set whatever `TERM` and `TERM_PROGRAM` the tmux server
  started with. A server started by launchd, a systemd unit or an IDE
  has neither, so the terminal check left extended keys off and
  Shift+Enter reached applications as a plain Enter. tmux sends the
  request only to a client whose terminal has the `extkeys` feature, so
  a terminal without it receives nothing. The `xterm*:extkeys` feature
  claim still follows the terminal check.

## [2.0.0] - 2026-10-17

### Changed

* **Breaking:** the `R` reload and the prefix-letter last-window bindings are
  unbound by default. Set `@sensible_revamped_reload_key` to `R` and
  `@sensible_revamped_last_window_key` to the prefix letter to bring them
  back. `C-p` and `C-n` stay bound.

### Fixed

* Version checks compare the major and minor numbers in bash instead of piping
  through `sort -V`, which some `sort` implementations lack and which made every
  version-gated option silently skip there.
* Negated and non-final assertions in the test suite now fail on bash 3.2,
  where a bare `! cmd` or `[[ ... ]]` before the last line never fails a test.
* The README no longer quotes a test count or caps the supported tmux at 3.5.
* The `R` reload binding keeps its confirmation message inside the binding.
  The bare `;` split the command at load, so the message fired on every load
  and the key only re-sourced the config.
* `terminal-overrides` and `terminal-features` entries are appended only when
  absent, so reloading the config no longer grows both lists without bound.
* `pane-base-index`, `renumber-windows`, `automatic-rename`,
  `extended-keys`, `extended-keys-format`, the older-tmux
  `aggressive-resize`, and the macOS `default-command` are applied only
  while they hold the tmux default, as the README promised. The README now
  states that the copy-mode bindings are always set, and no longer claims
  the plugin line must sit early in the config.
* The aggressive-resize hook no longer flips the global option on every
  attach. A normal client attaching no longer turns it back on under an
  attached iTerm2 control-mode client, and the earlier value is restored
  once the last control-mode client leaves.

### Added

* `@sensible_revamped_keys`. Setting it to `off` skips the `R` reload, the
  prefix-letter last-window, `C-p`, and `C-n`. Each was bound only while free,
  but a key is free only when this plugin loads, so a plugin loaded after it
  could still claim the same key and leave two bindings competing for it.

## [1.1.0] - 2026-06-30

### Added

* OSC 52 clipboard reach on tmux below 3.2 through an `Ms` terminal override for
  terminals known to honor it, so copy works over SSH on older tmux.
* Cursor-shape passthrough (`Ss`/`Se`) on tmux below 3.2, so vi and neovim switch
  between block and bar cursors.
* `tmux-direct` as the default-terminal when truecolor and its terminfo are both
  present, for native direct color.
* Truecolor fallback from terminfo when `COLORTERM` is unset, covering mosh and
  some emulators.
* `allow-passthrough all` on tmux 3.4+, keeping graphics updating in inactive
  panes, with `on` on 3.3.
* sixel and OSC 8 hyperlink terminal features on tmux 3.4+ for capable terminals.
* Termux clipboard support via `termux-clipboard-set`.
* vi copy-mode selection keys (`v`, `C-v`, `Enter`) and path-friendly
  `word-separators`.
* `set-titles on` and a longer `display-panes-time`, both default-aware.

### Changed

* Force-set options (`focus-events`, `set-clipboard`, `allow-passthrough`,
  `status-keys`) are now applied through the default-aware setter, so an explicit
  user value is preserved.
* Copy bindings are version-gated: `copy-pipe-and-cancel` is emitted only on tmux
  2.4+, and the `vi-copy`/`emacs-copy` key tables are used below it, so copy works
  down to the 1.9 floor.
* `screen-256color` is treated as an unconfigured default-terminal so the
  `tmux-256color` upgrade fires.
* Nested screen and tmux TERM values are no longer tagged truecolor, avoiding
  garbled color inside a nested multiplexer.
* Broadened the CSI u extended-keys allowlist to Alacritty, Contour, Rio, st, and
  Konsole.
* WSL clipboard prefers an X11 tool over `clip.exe` when a display is present, so
  WSLg sessions keep UTF-8-safe copy.

## [1.0.1] - 2026-06-23

### Changed

* Reviewed the upstream `tmux-plugins/tmux-sensible` issues and pull requests.
  The control-mode-aware aggressive-resize (#78), the macOS `default-command`
  with `$SHELL` through `reattach-to-user-namespace` (#74, PR #75), and the
  XDG_CONFIG_HOME-aware config path (PR #68) are all already in place. No code
  change needed.

## [1.0.0] - 2026-06-20

### Added

* Version-aware normalization for tmux 1.9 and up. Every option is gated to the
  versions that support it, so nothing errors on the range TPM supports.
* Terminal capability setup: truecolor via terminal-features or the legacy Tc
  override, OSC 52 clipboard, undercurl, and CSI u extended keys, each per
  detected tmux version.
* Cross-platform clipboard: copy resolves to wl-copy, clip.exe, pbcopy, xclip, or
  xsel by environment, with OSC 52 as the universal fallback that also works over
  SSH.
* Worked-around bugs: the vim ESC delay, truecolor and italics misconfiguration,
  clipboard over SSH, and iTerm2 aggressive-resize breakage.
* Non-destructive defaults: preference options are applied only when still at the
  tmux default, so explicit user configuration is preserved.
* Full upstream tmux-sensible parity: every option plus all default key bindings
  (send-prefix, last-window, previous and next window, reload), each applied only
  when the key or option is still unset.
