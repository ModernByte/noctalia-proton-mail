# Proton Mail для Noctalia

[![Version](https://img.shields.io/github/v/release/code-warlord-dev/noctalia-proton-mail?label=version)](https://github.com/code-warlord-dev/noctalia-proton-mail/releases)
[![CI](https://github.com/code-warlord-dev/noctalia-proton-mail/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/code-warlord-dev/noctalia-proton-mail/actions/workflows/ci.yml)
[![License](https://img.shields.io/github/license/code-warlord-dev/noctalia-proton-mail)](LICENSE)

Виджет панели Noctalia и панель входящих для бесплатной Tauri-обёртки
[`proton-mail-web`](../proton-mail-web). Плагин читает снимок входящих,
который обёртка пишет в
`$XDG_DATA_HOME/dev.modernbyte.protonmail/inbox.json` (по умолчанию
`~/.local/share/dev.modernbyte.protonmail/inbox.json`), и выполняет действия
через CLI обёртки:

- **Написать** → `proton-mail-web --compose`;
- **Отметить прочитанным** → `proton-mail-web --mark-read <id>`;
- **Открыть письмо** → `proton-mail-web --open-message <id> --conversation-id <cid>`;
- **Обновить входящие** → `proton-mail-web --refresh-inbox`.

Плагин и обёртка — отдельные проекты; сначала установите
[`proton-mail-web`](https://github.com/code-warlord-dev/proton-mail-web),
затем плагин и включите его в конфигурации Noctalia.

## Установка

Обёртка:

```bash
curl -fsSL https://raw.githubusercontent.com/code-warlord-dev/proton-mail-web/main/install.sh | bash
```

Плагин одной строкой (ставит файлы в
`${XDG_DATA_HOME:-~/.local/share}/noctalia-plugins/proton-mail` и самой
перезагружает плагин, если Noctalia запущена):

```bash
curl -fsSL https://raw.githubusercontent.com/code-warlord-dev/noctalia-proton-mail/main/install.sh | bash
```

Можно задать версию: `VERSION=v0.2.0 curl ... | bash`.

Для разработки можно оставить симлинк:

```bash
mkdir -p ~/.local/share/noctalia-plugins
ln -sfn /home/shared/projects/noctalia-proton-mail \
  ~/.local/share/noctalia-plugins/proton-mail
```

В `~/.config/noctalia/conf.d/90-plugins.toml` добавьте
`"modernbyte/proton-mail"` в `plugins.enabled`, а в конфигурации панели —
виджет `"modernbyte/proton-mail:mail"` (см. `docs/noctalia-panel.md` в
`umbriel-settings`). Затем:

```bash
noctalia msg plugins update local-patched
noctalia msg config-reload
```

## Поведение

- **Виджет** показывает иконку `mail`, бейдж непрочитанных и точку статуса:
  `primary` — runtime на связи, `warning` — снимок устарел или требуется
  вход (`auth_required`), `error` — сервис недоступен или данных ещё нет.
  ЛКМ открывает панель входящих, ПКМ создаёт новое письмо.
- Команды выполняются через CLI обёртки; если runtime запущен (в том числе
  в фоне через `systemd --user`), CLI использует его Unix-сокет и не требует
  открытого окна GUI.
- **Панель** показывает последние входящие из снимка: непрочитанные
  подсвечены, доступны кнопки «Отметить прочитанным» и «Открыть письмо».
  «Написать» открывает composer в приложении. При офлайне показываются
  последние сохранённые письма и кнопка запуска Proton Mail.
- Снимок считается устаревшим, если ему больше 3 минут (`STALE_AFTER_MS`
  в `service.luau`); приложение обновляет его каждые 20 секунд и после
  действий в интерфейсе.

## Настройки

- `binary` (по умолчанию `proton-mail-web`) — имя или путь к CLI обёртки;
- `glyph` (по умолчанию `mail`) — глиф виджета панели.

## История изменений

См. [CHANGELOG.md](CHANGELOG.md).

## Лицензия

MIT — см. [LICENSE](LICENSE).
