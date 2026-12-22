# Changelog

## 0.2.2 — 2026-12-22

### Fixed
- запуск GUI из плагина больше не приводит к закрытию окна: после
  `setsid -f` stdio дочернего процесса перенаправляется в `/dev/null`,
  чтобы приложение не падало при закрытии pipe Noctalia.

## 0.2.1 — 2026-12-22

### Fixed
- пример установки с `VERSION` в README: переменная передаётся в `bash`,
  а не в `curl`.

## 0.2.0 — 2026-12-22

### Added
- состояния `auth_required` и `service_unavailable` в сервисе, панели и виджете;
- переводы новых состояний (ru/en);
- RFC-001 по интеграции с фоновым Proton Mail Runtime;
- установка одной строкой через `install.sh`, CI и бейджи в README.

### Fixed
- путь к snapshot учитывает `XDG_DATA_HOME` (fallback `~/.local/share`).
