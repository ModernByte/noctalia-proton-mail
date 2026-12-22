# RFC-001: Noctalia Integration with Proton Mail Background Runtime

- **Status:** Proposed
- **Date:** 2026-12-22
- **Related RFC:** `proton-mail-web/docs/RFC-001-background-service.md`
- **Repository:** `code-warlord-dev/noctalia-proton-mail`

## 1. Purpose

This document defines how the Noctalia Proton Mail plugin integrates with the Proton Mail Background Runtime.

The plugin must work without requiring the Proton Mail GUI window to be open.

The plugin remains a presentation and interaction layer. It does not own Proton authentication, mail synchronization or persistent mail storage.

## 2. Responsibilities

### Plugin responsibilities

- Display inbox status.
- Display unread count.
- Display recent messages.
- Display synchronization freshness.
- Execute user-requested mail actions.
- Report runtime and authentication errors.
- Request the GUI to open when explicitly needed.

### Runtime responsibilities

- Own the Proton WebView session.
- Maintain authentication.
- Synchronize inbox state.
- Store local mail state.
- Execute mail operations.
- Provide the IPC and CLI interfaces.
- Publish the compatibility snapshot.

The plugin must never independently authenticate against Proton Mail.

## 3. Integration model

```
+-------------------------+
|       Noctalia          |
|                         |
| Widget                  |
| Inbox Panel             |
| Plugin Service          |
+------------+------------+
             |
             | CLI / JSON
             |
+------------v------------+
| proton-mail-web CLI     |
|                         |
| IPC client              |
+------------+------------+
             |
             | Unix Socket
             |
+------------v------------+
| Proton Mail Runtime     |
|                         |
| WebKitGTK               |
| Authentication          |
| Synchronization         |
| Local State             |
+-------------------------+
```

The plugin must not communicate directly with Proton Mail or manipulate the WebKit profile.

## 4. CLI contract

The plugin should continue using the configured `binary` setting.

The default remains:

```
proton-mail-web
```

The CLI becomes an IPC client rather than a command forwarder to an already visible GUI.

Required operations:

| CLI operation                               | Plugin use              |
| ------------------------------------------- | ----------------------- |
| `status --json`                             | Runtime status          |
| `inbox --json`                              | Inbox data              |
| `refresh`                                   | Request synchronization |
| `mark-read <id>`                            | Mark a message as read  |
| `open-message <id> --conversation-id <cid>` | Open a message          |
| `compose`                                   | Create a new message    |
| `open`                                      | Reveal the GUI          |

The existing command-line flags must remain supported during migration.

Commands must use argument arrays, not shell string concatenation.

## 5. Runtime states

The plugin should distinguish these states:

| State           | Meaning                             | UI behavior            |
| --------------- | ----------------------------------- | ---------------------- |
| `online`        | Runtime connected and data fresh    | Normal widget          |
| `stale`         | Last snapshot is too old            | Warning indicator      |
| `offline`       | Runtime unavailable or disconnected | Offline indicator      |
| `auth_required` | User must authenticate              | Authentication warning |
| `starting`      | Runtime is initializing             | Loading indicator      |
| `error`         | Unexpected runtime failure          | Error indicator        |

A missing runtime must not be confused with an expired Proton session.

The plugin must preserve the last valid inbox data when the runtime becomes unavailable.

## 6. Snapshot compatibility

During the migration, the plugin continues to support the existing snapshot:

```
$XDG_DATA_HOME/dev.modernbyte.protonmail/inbox.json
```

Default:

```
~/.local/share/dev.modernbyte.protonmail/inbox.json
```

Schema version 1 remains supported.

The plugin must not become a writer of this file.

The runtime is its sole owner.

After the CLI/IPC contract becomes stable, the plugin may migrate from direct snapshot reading to CLI-based status and inbox queries.

The transition must not require a simultaneous update of both repositories.

## 7. Polling and refresh behavior

The existing plugin refresh cycle may remain during the compatibility phase.

The plugin should:

- check snapshot freshness;
- avoid redundant state publication;
- avoid triggering synchronization on every UI update;
- coalesce repeated refresh requests;
- preserve cached inbox data on temporary failures.

A future direct CLI polling implementation should use a reasonable interval and avoid spawning a new process every 1.5 seconds without necessity.

Push notifications and persistent IPC connections are explicitly deferred.

## 8. Command behavior

### Compose

The plugin requests `compose`.

The runtime opens the composer in the existing WebView context.

### Mark as read

The plugin sends the message identifier.

The runtime performs the operation and updates its local state after confirmation.

### Open message

The plugin sends the message and conversation identifiers.

The runtime reveals the GUI if necessary and navigates the existing WebView to the requested message.

### Refresh

The plugin requests a synchronization operation.

The plugin does not implement its own Proton refresh logic.

### Open application

The plugin explicitly requests the GUI to become visible.

This operation must not start a second WebView profile owner.

## 9. Configuration

The existing configuration remains valid:

```
binary = "proton-mail-web"
glyph = "mail"
```

The `binary` setting must continue supporting an absolute executable path.

No new mandatory configuration settings are required for the first migration stage.

## 10. Error handling

The plugin must handle:

- missing CLI binary;
- unavailable runtime;
- socket connection failure;
- malformed CLI response;
- unsupported protocol version;
- authentication required;
- synchronization failure;
- operation timeout.

Failures must not crash the Noctalia plugin service.

A failed command must not silently appear successful.

Error notifications should be concise and must not expose authentication data.

## 11. Migration stages

### N1 — Compatibility

- Keep current snapshot reading.
- Keep current widgets and panel.
- Preserve existing CLI action calls.
- Update status handling for `auth_required` and runtime availability.

### N2 — Background runtime

- Verify that the runtime updates snapshots without a visible GUI.
- Verify that all current plugin actions work against the background runtime.
- Keep the existing snapshot schema.

### N3 — IPC-backed CLI

- Migrate commands to the runtime IPC client.
- Keep existing CLI flags as compatibility aliases.
- Add structured status and inbox output.

### N4 — Direct runtime client

Evaluate whether the plugin should use the CLI for all reads or retain snapshot polling for read-only state.

Choose the simplest reliable approach supported by Noctalia's runtime APIs.

Do not introduce custom socket handling in Luau without a demonstrated need.

## 12. Acceptance criteria

The integration is accepted when:

1. Noctalia starts while the Proton Mail GUI is closed.
2. The plugin receives current inbox state.
3. Unread count is updated.
4. The panel displays cached messages.
5. Mark-as-read works without opening the GUI.
6. Refresh works without opening the GUI.
7. Authentication errors are displayed correctly.
8. Opening a message reveals the GUI only when necessary.
9. Runtime restarts do not crash the plugin.
10. Existing plugin configuration remains compatible.

## 13. Final decision

Noctalia remains a thin client.

The background runtime owns all Proton-specific behavior.

The plugin communicates through the supported CLI/IPC interface and keeps the existing snapshot integration during migration.

The plugin must never require a visible Proton Mail window for normal inbox monitoring and supported mail actions.
