# Changelog

## 0.2.4 — 2026-12-22

### Added
- add the Noctalia social preview image to the README.

## 0.2.3 — 2026-12-22

### Changed
- Migrated the project to the ModernByte organization and updated repository,
  badge, and installation links.
- Translated documentation and code comments to English.
- Removed the internal architecture planning document and the Russian locale
  file from the plugin repository.

### Fixed
- Declared external command dependencies in `plugin.toml` (`proton-mail-web`,
  `setsid`, `sh`) and removed unsupported `email` tag.

## 0.2.2 — 2026-12-22

### Fixed
- Launching the GUI from the plugin no longer closes the window: after
  `setsid -f`, the child process stdio is redirected to `/dev/null` so the
  app does not crash when Noctalia closes the pipe.

## 0.2.1 — 2026-12-22

### Fixed
- README installation example with `VERSION`: the variable is passed to
  `bash`, not `curl`.

## 0.2.0 — 2026-12-22

### Added
- `auth_required` and `service_unavailable` states in the service, panel, and
  widget;
- translations for the new states (ru/en);
- one-line installation through `install.sh`, CI, and README badges.

### Fixed
- Snapshot path respects `XDG_DATA_HOME` (fallback `~/.local/share`).
