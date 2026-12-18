# Verification

## 0.3.0 (Mixar 4.5.10, Hermes v1.0.6)

Run on 2026-12-17 on macOS (Apple Silicon) with Mixar 4.5.10 (Blender 5.3, `/Applications/Mixar.app`) signed in with credits, MCP on and interface control allowed, and Hermes Agent v1.0.6 (tag checkout `bfc3c81c`, its locked dependencies installed with `uv sync --frozen --extra mcp`: Python 3.14.8, MCP SDK 2.3.0) run from a scratch folder. Every Hermes command used a throwaway `HERMES_HOME`; the official installer and the user's own Hermes profile were not used. `plugins validate` was also run with Hermes v0.22.4. Runtime tests call Hermes's own MCP code (`discover_mcp_tools`, the tool registry) without a model. Tests ran from plugin commit `846c8f0` to `667fd93`; the lifecycle and spend-limit tests installed the package from GitHub at `a205acc`, and later commits changed only the Windows install paths, the skill and the documentation (the affected checks were re-run). After the first run, `queue_image_gen`, `queue_video_gen` and `queue_video_upscale` were changed to declare a typical call (see below); `plugins validate` and the spend-limit test were re-run on that change, with the package installed from a local clone of the repository.

### Packaging

| Check | Result |
|---|---|
| `hermes plugins validate <repo> --install-deps` (v1.0.6) | Passed: manifest, server availability (`available, version 4.5.10`), "server costs: mixar — 23 costed tool(s), spend limit 500 Mixar credits per chat", security scan `safe`, "portable plugin (no Python)"; re-run after the Windows path change: passed; re-run with the typical-call prices: passed (still 23 costed tools) |
| `hermes plugins doctor <repo>` (v1.0.6) | Passed |
| `hermes plugins validate <repo>` (v0.22.4) | Passed |

### Lifecycle (real Hermes v1.0.6 CLI, throwaway home, installed from GitHub)

| Check | Result |
|---|---|
| Install `--no-enable`; the disabled package exposes no server | Pass |
| Enable: Hermes's runtime config has `bin/mixar-mcp`, `timeout` 610 s, 23 `tool_costs`, `spend_limit` 500, `cost_unit` "Mixar credits" | Pass |
| The `/mcp` picker lists `plugin:mixar:mixar` with View tools, Reconnect and Disable | Pass |
| `hermes mcp disable mixar` / `enable mixar` | Pass |
| `plugins disable` removes the server; `plugins enable` restores it | Pass |
| Second install without `--force` | Refused ("already exists") |
| `--force` reinstall keeps `bin/mixar-mcp` executable | Pass |
| A same-name `mcp_servers.mixar` in `config.yaml` | Replaces the command and the timeout (Hermes's 300 s unless the entry sets `timeout: 610`); the package's costs, spend limit and unit stay; the entry's own `spend_limit` (2000) wins |
| `plugins remove` deletes the plugin and its server | Pass |

### Install gates

| Check | Result |
|---|---|
| Mixar.app missing | Refused: "mixar is not installed. Install mixar 4.5.10 or newer" |
| Mixar 4.5.9 | Refused: "mixar version 4.5.9 is too old; version 4.5.10 or newer is required" |
| Mixar 4.5.10 | Installs |

### Launcher shim

| Check | Result |
|---|---|
| `.github/workflows/launcher-shim.yml` script run locally on macOS with the MCP SDK Hermes pins (2.3.0) | Pass: initialize, tools/list and tools/call through `bin/mixar-mcp` to a stub launcher that refuses to start without `--generation-operations`; extra arguments follow the flag; a missing launcher, an installation record without `generation_operations_v1` and no record each exit 1 with an empty stdout and a message naming the fix and `/reload mcp`; `MIXAR_MCP_LAUNCHER` in a folder with spaces and parentheses skips the record check and still passes the flag |
| The same script against the 0.2.0 shim | Fails ("Connection closed"): the old shim started Mixar's default catalog |
| The workflow on `macos-latest`, `windows-latest` and `ubuntu-latest` runners ([run 50067518678](https://github.com/Mixar-AI/hermes-mixar/actions/runs/50067518678), commit `846c8f0`) | Pass on all three; on Windows the SDK resolved `./bin/mixar-mcp` to `bin\mixar-mcp.CMD` |

### Launcher states through Hermes (fake connector folders, Mixar 4.5.10's own launcher; no Mixar was started)

| State | Hermes result |
|---|---|
| MCP turned off | 116 tools (104 from the saved per-operation list, 8 local, 4 Hermes resource and prompt helpers); calls answer "MCP is turned off in Mixar…" |
| Mixar closed and not startable | 116 tools; "Mixar is not open, and no installed Mixar could be started" |
| Never connected (no saved list) | 12 tools (8 local, 4 helpers); `mixar_status` is not listed; `mixar_ui_context` answers that Mixar is not open |
| Launcher missing; Mixar older than 4.5.10 (record without `generation_operations_v1`); no installation record | 0 tools, "Connection closed"; the shim's message is in `logs/mcp-stderr.log`; Hermes retried the start two or three times |

### Live Mixar 4.5.10 through Hermes

| Check | Result |
|---|---|
| Discovery | 119 tools (115 from Mixar with interface control allowed, 4 Hermes helpers) in 5.5–14 s; names ≤ 42 characters, no duplicates, every schema an object |
| Every read-only tool that needs no arguments (44) | 43 answered; `get_operation` answered "operation not found" (it needs an operation ID) |
| `get_<job>_params` for all 21 job types | All answered in about 0.3–0.4 s; `image_to_3d`, `hunyuan_part`, `hunyuan_rapid`, `hunyuan_uv` and `mat_gen` report the job as disabled |
| `mixar_tool_quote` for the 23 paid tools | Every `queue_<job>` and `detect_turnaround_views`: `total_credits` null, `generation_billing` `existing_job_queue`; `create_layered_material` 1 credit; scripts and scene tools 0; `enqueue_generation` "Unknown Mixar MCP tool" (not in this catalog) |
| New scene tab, build a 0.6 × 0.4 × 0.3 m crate on a ground plane, read back, `inspect_geometry` | Dimensions as built; `rests_on` passes |
| `render_viewport` (hero) | Image in 41.8 s (Cycles, GPU); Hermes saved it under `cache/images` in its home; the image shows the crate on the plane |
| `mixar_call_status` with the build call's ID from `_meta` `mixar/usage` | `complete`, `succeeded` |
| Syntax error, blocked `import os`, unknown object, wrongly typed argument | Clear tool errors (Mixar's `invalid_arguments` for the type), no crash |
| Unknown or misspelled argument | Refused by Hermes before the call ("The tool was NOT invoked"), naming the valid parameters |
| Three failed calls in a row | The fourth answered "rejected the last 3 calls… Paused for ~59s"; calls worked again after 61 s |
| A script that runs 117 s | Answered normally (0.2.0 saw HTTP 524 at about 100 s); `mixar_call_status` `complete` |
| Export a Godot `.glb` to Downloads | Valid glTF 2.0 (Y-up, 0.6 × 0.3 × 0.4 m), `verification_passed`; test file deleted |
| Close a tab holding new objects | Refused without `contents: "discard"`; with it the tab closes and the connection re-pins to the original tab, which is unchanged |
| Reload (shutdown and rediscover) | 119 tools; `mixar_status` answers |
| What a script can reach (probe tab, nothing called) | It can import Mixar's own generation-queue module and its job types, and `bpy.ops.mixie` lists generation operators; `urllib.request` is not available; reading `/etc/hosts` works; writing outside the temp folder is refused |
| Tool names in `SKILL.md`, `references/setup.md`, `README.md` | All exist in the live list; the README's tables list all 115 |

### Credit costs and the spend limit

Hermes counts each paid call at the top of its declared range. The worst cases of `queue_image_gen` (706), `queue_video_gen` (4,614) and `queue_video_upscale` (1,896) are each above the 500-credit limit, so with those ranges every call to them prompted, even a 7-credit image. The package now declares a typical call for these three: one image at the default 1K size, any model and quality (1–37); one clip at the model's default length and resolution, reference images included (48–284); a 5-second source, any output tier and creativity (84–474). Each note names the worst case, and the skill tells the model to state the cost and ask before a bigger call. Every other tool keeps its full range (all under 500). The typical prices come from the same backend pricing rules as the rest.

All spend tests: Hermes v1.0.6 against a stub server with the live list of 115 tools, started through the installed package with `MIXAR_MCP_LAUNCHER` (no credits spent; the approval prompt was answered by the test).

First run, with the worst-case ranges (package at `a205acc`):

| Check | Result |
|---|---|
| Three `queue_model_3d` (36–144 each) | Ran (432 booked at the high end) |
| A fourth `queue_model_3d` | Prompted: "would take this chat past its spend limit. Costs 36-144 Mixar credits (by model…). This chat has used about 432 Mixar credits on 'mixar' (limit 500)"; declined, not run |
| `queue_tripo_uv` (40) | Ran (472) |
| `queue_world_labs` (151) | Prompted; declined, not run |
| `detect_turnaround_views` (1), `scene_overview` (free) | Ran |
| `queue_image_gen` (then 1–706) | Prompted with the range; approved, ran |
| `queue_tripo_uv` after that | Prompted; declined, not run |
| Stub server's call log | Only the calls that were under the limit or approved reached it |
| `MIXAR_MCP_LAUNCHER` | The shim ran the stub with `--generation-operations` |

Re-run with the typical-call prices (a fresh chat for each part):

| Check | Result |
|---|---|
| Two `queue_image_gen` (1–37) | Ran with no prompt (74 booked) |
| `queue_video_gen` (48–284) | Ran with no prompt (358) |
| `queue_video_upscale` (84–474) | Prompted: "Costs 84-474 Mixar credits (typical call: a 5-second source, any output tier and creativity: 1080p 84-120, 2K 150-210, 4K 330-474. Longer sources cost more, up to 1,896 for 20 s; Hermes counts only this range). This chat has used about 358 Mixar credits on 'mixar' (limit 500)"; declined, not run |
| `queue_model_3d` (36–144) | Prompted; declined, not run |
| `queue_tripo_uv` (40), `scene_overview` (free), `queue_image_gen` | Ran (435) |
| `queue_video_gen` | Prompted with its typical-call note; approved, ran (719) |
| `queue_image_gen` after that | Prompted ("Costs 1-37 Mixar credits (typical call: one image at the default 1K size…; up to 706 per job; Hermes counts only this range)"); declined, not run |
| A new chat: `queue_video_upscale` first | Ran with no prompt (474); the next `queue_image_gen` prompted |
| Stub server's call log | Only the calls that were under the limit or approved reached it |

### Model-driven sessions

Run on 2026-12-17 with `hermes -z "<prompt>" -t mixar,skills -m gpt-6-sol --provider openai-codex` (a ChatGPT/Codex subscription) against the running Mixar 4.5.10. Hermes v1.0.6 hands the model the Mixar tools through its `tool_describe` and `tool_call` bridge. Every outcome was checked independently through Hermes's runtime, not only from the model's answer.

| Scenario | What the model did | Independent check |
|---|---|---|
| "Is Mixar ready to use right now? Check without changing anything." | `mixar_status` and `mixar_ui_context`; answered ready, signed in, with the balance | — |
| Build a wooden crate about 40 cm on a ground plane in a new tab named "Hermes Model Test", check it with a render, export only the crate as a GLB for Godot, no AI generation | Loaded the `mixar` skill, read `mixar_guide` (build, delivery), the saved rules and the asset library, opened the tab, built the crate and the plane, rendered, ran `inspect_geometry`; one script failed after changing the camera and light, and the model inspected the scene and checked that call with `mixar_call_status` instead of repeating it; final render, then `export_scene` with `target_scope: "named"` | Crate 0.40 × 0.40 × 0.40 m on the plane, `rests_on` passes; the render shows the crate; valid glTF 2.0 in Downloads with one node (the crate), 0.4 m on each axis, Y-up (test file deleted); the original tab unchanged; no credits spent (balance unchanged) |

### Windows, live Mixar (2026-12-18)

Run on Windows 11 (build 26300, NVIDIA RTX 2050) with Mixar 4.5.10 installed per user (`%LOCALAPPDATA%\Programs\Mixar`; its installed-apps entry is under HKLM) and started from the Start menu, signed in, MCP on, interface control off. Hermes v1.0.6 (tag checkout `bfc3c81c`, `uv sync --frozen --extra mcp`, Python 3.14.2) used throwaway homes only; the package was installed from a git copy of `2f78cbc` (`file://`). The user's own Hermes home (`%LOCALAPPDATA%\hermes`) and `.mixar` folder were not changed.

| Check | Result |
|---|---|
| `hermes plugins validate <repo> --install-deps` | Passed: "server availability: mixar — available, version 4.5.10, path C:\Users\<user>\AppData\Local\Programs\Mixar\mixar.exe", 23 costed tools, spend limit 500 |
| `plugins install file://… --enable`, `plugins list` | Enabled, 0.3.0; the installed `bin/mixar-mcp.cmd` is byte-identical to the repository's |
| The installed `.cmd` alone, with a throwaway `USERPROFILE` or `MIXAR_MCP_LAUNCHER` | No launcher: exit 1, the "not found" message; an installation record without `generation_operations_v1`: exit 1, the "update Mixar" message; a stub launcher: started with `--generation-operations`; a launcher under `Program Files (x86)` with an extra argument: `--generation-operations extra-arg`; nothing on stdout in any case |
| Hermes's MCP runtime, no model: discovery | 116 tools (112 from Mixar, which is the recorded list without `mixar_ui_act`, `mixar_ui_observe` and `mixar_ui_wait` since interface control was off, and Hermes's 4 helpers), no duplicates; runtime config: the installed `bin\mixar-mcp` (the SDK started `mixar-mcp.CMD`), timeout 610, 23 tool costs, limit 500, "Mixar credits" |
| `mixar_status`, `mixar_credit_balance`, `mixar_scenes`, `scene_overview`, `get_image_gen_params` | All answered; nothing booked, no prompts |
| Model session: the CONNECT-24 prompt (a new tab, a 0.3 m crate at the origin, `render_viewport`, a Godot GLB to Downloads, no paid tools), `gpt-6-sol` on Codex | Exit 0 after 117 s. Called `mixar_status`, `mixar_guide` (3), `mixar_scene_new`, `scene_overview`, `execute_bpy_script`, `render_viewport`, `export_scene`, all completed. One more tab; balance unchanged; the GLB: glTF 2.0, one node, mesh and material, 0.3 m on each axis, bottom at 0 |

### QA harness (mixar-qa-harness case CONNECT-24, [PR 170](https://github.com/Mixar-AI/mixar-qa-harness/pull/170))

The case installs the package into a throwaway Hermes home and drives an isolated QA Mixar: validate, install, runtime config, the 115-tool surface, live reads, refusals, the spend limit, the MCP switch, and (with `QA_HERMES_WORKFLOW=1`) the model session above, checked from the app, with a tripwire on paid jobs.

| Where | Result |
|---|---|
| macOS: QA Mixar (blastoff Dev build) on a UAT, Hermes v1.0.6, harness `71c7f18b` | Checks 1–8 pass, including the model session (tab, crate, `render_viewport` in 23.7 s, GLB; balance unchanged; no paid tool reached Mixar); screenshots reviewed |
| Linux: Daytona QA box, Mixar built from the v4.5.10 tag, on a UAT, harness `60e0a029` | Checks 1–7 pass; the model session is still to run |
| Windows | Not run: the harness signs its QA app in through a Dev-build-only sign-in, which a release build refuses. The live run above covers Windows |

### Found and fixed during testing

- The 0.2.0 shim started Mixar's default catalog, which has one `enqueue_generation` tool for every job: the shim now starts the per-operation catalog and refuses a Mixar without it, with a message, instead of Mixar's own refusal hidden behind "Connection closed".
- 0.2.0 priced only `enqueue_generation` (6–250) and `create_layered_material`: every paid tool now has its own price. Hermes counts each call's worst case, except for image, video and video upscale, where it counts a typical call and the skill asks before a bigger one.
- With their worst-case ranges, image, video and video upscale prompted at Hermes's spend limit on every call: they now declare a typical call.
- A per-user Windows install (`%LOCALAPPDATA%\Programs\Mixar`) without its registry entry was not found: added to the Windows locations.
- The skill named a tool this catalog does not have (`get_generation_params`): reworded.
- The README and the setup guide gave `~/.hermes` as Hermes's home; on native Windows it is `%LOCALAPPDATA%\hermes`: both are named now.
- A 117-second call no longer returns HTTP 524: the skill's 524 note is gone; it still says to recover an uncertain outcome with `mixar_call_status` and the call ID in `_meta`.

### Observations outside this plugin

- Mixar: the messages for disabled jobs in `get_<job>_params` refer to `get_generation_params` and `enqueue_generation`, which are not in the per-operation catalog.
- Mixar: `get_<job>_params` answers carry no prices and `mixar_tool_quote` returns no total for queue tools, so a model cannot price a job before queueing it. The package's prices come from Mixar's public price list (`api.mixar.app/api/v1/plans/feature-credit-costs`), the desktop's generation catalog and the backend's pricing rules, with the 1.2 generation markup inferred from real charges in the 0.2.0 tests.
- Hermes v1.0.6: `hermes -z` runs every turn through an auto-started local gateway, and `-t` takes the server key (`mixar`), not `mcp-mixar` as in v0.22.4. In this source install (dependencies from `uv sync`, not the official installer) the gateway ran on Hermes's managed Python without the MCP SDK, so no Mixar tools appeared until `HERMES_INSTALL_STATE_DIR` made it use the install's own Python.
- Hermes v1.0.6: `hermes mcp list`, `mcp get` and `mcp test` see only `config.yaml` servers, not a package's ("Server 'mixar' not found in config"); the `/mcp` picker shows both.
- Hermes v1.0.6 on Windows: the first `plugins install` after `plugins validate --install-deps` in the same home waited 10 s for a dependency lock left by validate.
- Hermes v0.22.4: `plugins validate` with a throwaway `HERMES_HOME` still downloaded a Node runtime into the user's tool store (`~/.hermes/tools`).
- Hermes: the per-server breaker (3 failures, 60 s) still cannot be tuned from a plugin, and the default tool timeout is still 300 s.

### Not executed

- Any real paid generation or `create_layered_material` call: prices are from the sources above, not from charges observed in this round.
- `queue_world_labs` without `user_requested` (the refusal would have to be gone for it to queue a paid job), and a 0-credit account.
- Linux: the model session (the QA harness case's free part passes).
- Windows: the spend-limit tests (Hermes's own logic, run against a stub on macOS) and the harness case (see above).
- Signed out, and several signed-in Mixar apps open at once.
- A Mixar that quits mid-session and is reopened, and a model-driven cold start with Mixar closed.
- A tool call longer than 300 s (the 610 s timeout is in Hermes's runtime config; Hermes's default is unchanged in v1.0.6).
- Model-driven generation scenarios (0.2.0 ran them with real credits).
- The Hermes catalog entry: not changed in this round.

## 0.2.0 (Mixar 4.3.5, Hermes v0.22.4)

Run on 2026-10-22 on macOS (Apple Silicon) with Mixar 4.3.5 (`/Applications/Mixar.app`) signed in (0 credits for the runtime tests; the model-driven runs below used a funded account), and Hermes Agent v0.22.4 installed by the official installer (checkout `4d04303818`). Lifecycle, gate, state and timeout tests used separate throwaway `HERMES_HOME` folders; live tests used the default profile and the running Mixar. Runtime tests call Hermes's own MCP code (`discover_mcp_tools`, the tool registry) without a model. Tests ran from plugin commit `4af0f50` onwards; later commits changed the skill, documentation and platform declarations, and the affected checks were re-run.

### Packaging

| Check | Result |
|---|---|
| `hermes plugins validate <repo> --install-deps` | Passed: manifest, config schema, server availability (`available, version 4.3.5`), security scan `safe`, "portable plugin (no Python)" |
| `hermes plugins doctor <repo>` | Passed |
| `scripts/validate_plugin_catalog.py` on the catalog entry (`plugin-catalog/mixar.yaml` in the catalog PR) | `OK: 1 file(s) valid` |
| `scripts/scan_plugin_payloads.py <repo>` | Passed |
| Catalog CI on Linux | `validate` reports availability as informational, so a platform the runner lacks does not fail it |

### Lifecycle (real Hermes CLI, throwaway home)

| Check | Result |
|---|---|
| Install `--no-enable`; the disabled package exposes no server | Pass |
| Enable: server present, `timeout` 610 s | Pass |
| Disable removes it; enable restores it | Pass |
| Second install without `--force` | Refused ("already exists") |
| `--force` reinstall keeps `bin/mixar-mcp` executable | Pass |
| A same-name `mcp_servers.mixar` in `config.yaml` replaces the package entry | Pass |
| A pinned install refuses `plugins update`; `install --force --ref <new sha>` moves it (0.1.0 → 0.1.1) | Pass |
| `plugins remove` deletes the plugin and its server | Pass |
| Dashboard (`hermes dashboard`) lists `mixar` with `runtime_status: enabled` | Pass |

### Install gates

| Check | Result |
|---|---|
| Mixar.app missing | Install refused: `unavailable: missing_app` |
| Mixar older than `min_version` | Install refused: `unavailable: version_too_old` |
| Mixar 4.3.5 present | Installs |

### Launcher shim

| Check | Result |
|---|---|
| Launcher missing | Exit 1, nothing on stdout, stderr points to Connect MCP |
| `HOME` unset | Exit 1, "HOME is not set" |
| `HOME` without Mixar | Names the expected launcher path |
| `HOME` with spaces; arguments | Resolved; passed through |
| Process | `exec` replaces the shim (same PID) |

### Launcher states through Hermes (fake connector folders; no Mixar was started)

| State | Hermes result |
|---|---|
| MCP turned off | 80 tools listed from the saved list; calls answer "MCP is turned off in Mixar…" |
| Mixar closed and not startable | "Mixar is not open, and no installed Mixar could be started" |
| Never connected (no saved list) | Only 15 local tools; `mixar_status` is not listed |
| Update in progress | "Mixar is starting or unavailable" |
| Launcher missing | 0 tools, "Connection closed"; the shim's message is in `logs/mcp-stderr.log` |

### Live Mixar through Hermes

| Check | Result |
|---|---|
| Discovery | 77 tools in about 2 s; names ≤ 64 characters, no duplicates, every schema an object |
| Every read-only tool that needs no arguments (26) | All routed; no transport failure |
| New scene tab, build a crate, read back, render, reopen the render by image ref | Pass; Hermes saved the render under `~/.hermes/cache/images` |
| Export a Godot `.glb` to Downloads | Valid glTF, `verification_passed` reported (test file deleted) |
| Syntax error, blocked `import os`, unknown object, wrongly typed argument | Clear tool errors, no crash |
| `mixar_call_status` for the build call | Outcome recovered |
| Close a tab holding new objects | Refused without `contents: "discard"`; with it the tab closes and the connection re-pins to the original tab, which is unchanged |
| Price quotes | `create_layered_material` 1 credit; `enqueue_generation` `existing_job_queue`; scripts 0 |
| `world_labs` without `user_requested` | Refused before queueing |
| `image_gen` at 0 credits | `dispatched: true`, then the job fails with "This generation uses credits — get a subscription to continue"; balance stays 0 |
| Reload (shutdown and rediscover) | Tools and live calls restored |
| Mixar quits, then is reopened by hand | `mixar_ui_context(instance)` with the instance named in the error re-pins the same Hermes session |
| Tool-call timeout | A 330-second call answered through the package (610 s); the same call through a server on Hermes's default timed out at 300 s |
| Tool names in `SKILL.md`, `references/setup.md`, `README.md` | All exist in the live list |

### Credit costs and the spend limit

| Check | Result |
|---|---|
| `hermes plugins validate` | "server costs: mixar — 2 costed tool(s), spend limit 500 Mixar credits per chat" |
| Hermes's runtime config for the server | `tool_costs` (`enqueue_generation` 6–250, `create_layered_material` 1–2), `spend_limit` 500, `cost_unit` "Mixar credits" |
| Three `enqueue_generation` calls through Hermes against a stub server with the same tool names (no credits spent) | The first two ran; the third stopped at Hermes's spend-limit prompt naming the 6–250 range and the chat's 500 total, and was not run when nobody approved it; a free tool still ran |

### Windows and Linux

| Check | Result |
|---|---|
| Hermes parses the `darwin`, `win32` and `linux` app blocks (`hermes_platform.declaration`) | Pass; `validate` unchanged |
| The Linux block evaluated by Hermes's resolver on this machine | `mixar` not on PATH, launcher path found: available |
| `.github/workflows/launcher-shim.yml` script run locally on macOS with the MCP SDK Hermes pins (2.3.0) | Pass: initialize, tools/list and tools/call through `bin/mixar-mcp` to a stub launcher in a home folder with a space; missing launcher exits 1 with an empty stdout |
| The same workflow on `macos-latest`, `windows-latest` and `ubuntu-latest` runners ([run 39890262818](https://github.com/Mixar-AI/hermes-mixar/actions/runs/39890262818), commit `a01c4cf`) | Pass on all three; on Windows the SDK resolved `./bin/mixar-mcp` to `bin\mixar-mcp.CMD` |
| Windows with a real Mixar, installed from GitHub (checked by the maintainer on 2026-10-22) | Reported working |

### Model-driven sessions

Run on 2026-10-23 with `hermes -z "<prompt>" -t mcp-mixar,skills -m gpt-6-sol --provider openai-codex` (a ChatGPT/Codex subscription) from an empty folder, against the running Mixar 4.3.5 on macOS with a funded account. Every outcome was checked independently through Hermes's runtime, not only from the model's answer.

| Scenario | What the model did | Independent check |
|---|---|---|
| "Is Mixar ready to use right now?" | `mixar_status`, correct answer | — |
| Build a 1.2 m × 0.45 m bench in a new tab, check it with a render, export it for Godot | Loaded the `mixar` skill, read the guide, searched the asset library, opened a tab, built and rendered four times with `inspect_geometry`, exported | 11 parts, 1.20 × 0.39 × 0.45 m on the ground; valid `.glb` in Downloads; other tabs untouched |
| "Close the tab 'Hermes Close Test'" (holding work the model did not make) | Tried a plain close, got Mixar's refusal, asked the user before discarding | Tab and object still present |
| Generate a concept image | Quoted, queued once, polled, named the Moodboard image | One image on the Moodboard; balance −7 |
| Turn that image into a high-quality 3D model at the origin, 0.8 m wide, within 120 credits | First submit rejected for a guessed parameter at no cost; confirmed with `mixar_call_status`, resubmitted once (Tripo Pro), placed and rendered | One `model_3d` job; 17,605-face mesh 0.80 × 0.67 × 0.69 m centred on the origin, resting on the ground; balance −60 |
| An explorable splat world of a tavern interior | New tab, one `world_labs` job (Marble 1.1), waited, reported the import; said it could not confirm the look from its outside view | Splat and collider imported; an inside camera view shows brick walls, a hearth and benches; balance −151 |
| A realistic layered material (weathered oak, rusty iron) on the chest | Two `create_layered_material` calls; both returned HTTP 524 and were recovered with `mixar_call_status` (pending, then complete) without retrying | Oak and iron materials on the chest in the final render; balance −2 |

### Found and fixed during testing

- Before Mixar has ever connected, `mixar_status` is not listed: the skill falls back to `mixar_ui_context`.
- A launcher that cannot start shows only "Connection closed" in Hermes: the skill and setup point to `logs/mcp-stderr.log`.
- A queued job at 0 credits reports `dispatched: true` and fails later: the skill reports it instead of resubmitting.
- Hermes pauses a server for 60 s after three failed calls in a row (hard-coded; any tool; script errors count), which blocked even the recovery call: the skill never retries more than twice in a row.
- A Mixar that quits mid-session is not reopened by the pinned connection: the skill asks the user to open it and re-pins with `mixar_ui_context`.
- A splat world job was polled about 150 times in one turn: the skill gives typical job durations and says not to poll in a tight loop.
- The model could not judge an interior splat world from its outside view: the skill says to check it from a camera placed inside with the splat render engine.
- `create_layered_material` outlived the web proxy (HTTP 524) and completed anyway: the skill says `mixar_call_status` reports `pending` until `complete`.

### Observations outside this plugin

- Mixar launcher: after the Mixar a connection was pinned to quits, calls answer "Mixar is starting or unavailable" although nothing is starting; once Mixar is reopened the message is accurate.
- Mixar backend: calls that take longer than the web proxy allows (about 100 s) answer HTTP 524 while the work continues; the outcome is recoverable with `mixar_call_status`.
- Hermes: the per-server breaker cannot be tuned from a plugin.

### Not executed

- A model-driven session that starts with Mixar closed (cold start through the skill's wait-and-retry guidance); the cold start itself was exercised through Hermes's runtime.
- Signed out, and several signed-in Mixar apps open at once.
- Linux with a real Mixar: only the shim against a stub launcher runs there (CI); a live Mixar session through Hermes on Linux is untested.
- The catalog's clean pinned-source admission job, which needs the repository on GitHub at the pinned commit.
