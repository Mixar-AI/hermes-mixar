# Setting up Mixar for Hermes

Installation, MCP availability and scene readiness are separate states. Check each in order.

## 1. Install Mixar

Download Mixar 4.5.10 or newer from https://www.mixar.app. Hermes refuses this package when it cannot find Mixar, or when the installed version is older than 4.5.10:

- macOS: move `Mixar.app` to `/Applications` or `~/Applications`.
- Windows: run the installer. By default it installs for the current user in `%LocalAppData%\Programs\Mixar`; an all-users install goes to `%ProgramFiles%\Mixar`. Hermes finds either through the installed-apps entry.
- Linux: Mixar is a portable archive with no fixed folder. Open Mixar once before installing the plugin (that writes the launcher Hermes checks for), or put its `mixar` executable on `PATH`. Linux has no version check at install, but the launcher still refuses a Mixar older than 4.5.10.

Mixar updates itself; the plugin never downloads or updates Mixar. After updating from an older Mixar, open it once so it rewrites its launcher record, then reload MCP in Hermes.

## 2. Sign in and turn on MCP

1. Open Mixar and sign in from the profile menu.
2. Open the profile menu > **Connect MCP**.
3. The status line should read "MCP is on · AI apps can connect to this Mixar". If it says MCP is off, click **Turn on**.
4. Optional: switch on **Let AI apps control Mixar's interface** to allow the `mixar_ui_observe`, `mixar_ui_act` and `mixar_ui_wait` tools.

Mixar writes the launcher this package starts, `~/.mixar/connector/mixar-mcp` (`%USERPROFILE%\.mixar\connector\mixar-mcp.cmd` on Windows), and its record `installation.json` beside it, while it runs. With MCP off the launcher only answers that MCP is turned off. If the launcher is missing after these steps, quit and reopen Mixar.

## 3. Reload MCP in Hermes

Run `/reload mcp` in the Hermes session (the old `/reload-mcp` answers with the new spelling), or start a new session. The `/mcp` picker (or `hermes mcp` in a terminal) lists the server as `plugin:mixar:mixar`; there you can view and switch off single tools, reconnect the server, or disable it. Then call `mixar_status` (or `mixar_ui_context` when `mixar_status` is not listed yet): an answer naming the desktop and the scene means Mixar is ready.

If no Mixar tools appear at all, the launcher did not start. Hermes shows "Connection closed" for the `mixar` server, and `logs/mcp-stderr.log` under the Hermes home (`~/.hermes` by default; `%LOCALAPPDATA%\hermes` on Windows) holds the launcher's own message:

- "Mixar's MCP launcher was not found at …": steps 1 and 2 are not done yet.
- "the installed Mixar lacks the per-operation tool catalog (generation_operations_v1)": update Mixar to 4.5.10 or newer and open it once.

Hermes retries a server that cannot start only every few minutes, backing off to once an hour, so run `/reload mcp` after fixing it instead of waiting.

## Credits and the spend limit

The package declares a credit range for each paid tool. Hermes names the range when it asks for approval and asks before a chat passes 500 Mixar credits. To change that limit, add a `mixar` entry under `mcp_servers` in the Hermes `config.yaml` with your own `spend_limit` (`0` turns it off); note that such an entry replaces the package's command, so it must repeat it, and it also drops the package's 610-second tool-call timeout unless you set `timeout: 610` yourself. The declared costs stay.

## Development and QA builds

`MIXAR_MCP_LAUNCHER` points the package at another launcher (for example a source build's), and `MIXAR_MCP_DISCOVERY_DIR` at another discovery folder. Set them in the shell or in the Hermes profile's `.env`; when unset, the defaults apply. With `MIXAR_MCP_LAUNCHER` set, the package skips the installation record check (a development build may keep it elsewhere) but still starts the launcher with `--generation-operations`.

## Platforms

The package runs on macOS, Windows and Linux. Hermes must run on the same computer as Mixar: the launcher only reaches the Mixar app on its own computer.
