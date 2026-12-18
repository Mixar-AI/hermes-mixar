# Mixar for Hermes Agent

Connect [Hermes Agent](https://github.com/NousResearch/hermes-agent) to [Mixar](https://www.mixar.app), the AI-native 3D editor built on Blender 5.3. With this plugin Hermes can build and edit 3D scenes, generate models, textures, rigs, animation, images, video and splat worlds with AI, render stills and turntables, and export game-ready assets for Unity, Unreal and Godot.

The plugin is a portable Agent Plugin package:

- `mcp.json` starts the MCP server that Mixar installs for the signed-in user, through `bin/mixar-mcp` (`bin/mixar-mcp.cmd` on Windows), in Mixar's per-operation tool catalog: each kind of AI generation is its own tool with its own credit price.
- `skills/mixar` teaches Hermes the Mixar workflow: check readiness, read the scene, build in small steps, verify with a render, look up a generation's options before queueing it, and deliver.
- `plugin.json` tells Hermes to offer the server only when Mixar 4.5.10 or newer is installed, gives scene calls a 610-second tool-call timeout, and declares each paid tool's credit range with a spend limit of 500 Mixar credits per chat.

## Requirements

- Mixar Desktop 4.5.10 or newer on macOS, Windows or Linux. Hermes refuses the install when it cannot find it or finds an older version (see [Platforms](#platforms) for where it looks), and the launcher refuses a Mixar without the per-operation catalog.
- A Mixar account, signed in in the app, with **Connect MCP** turned on. Both are done once in Mixar's interface.
- Hermes running on the same computer as Mixar. The launcher only reaches the Mixar app on its own computer, so a Hermes on a remote server or in a container cannot use this plugin.
- Hermes Agent v0.22.3 or newer. Version 0.3.0 was tested on Hermes v1.0.6; see [VERIFICATION.md](VERIFICATION.md).

Hermes supplies the model. You do not need a Mixar API key, a personal access token or a separate Python environment: the launcher runs on Mixar's embedded Python.

## Install

From the Hermes plugin catalog (Hermes Market in the desktop app, which also shows updates with an **Update** button):

```bash
hermes plugins install mixar
```

Or straight from GitHub:

```bash
hermes plugins install Mixar-AI/hermes-mixar --enable
```

Then in Mixar: sign in, open the profile menu > **Connect MCP**, and check that the status line reads "MCP is on". Run `/reload mcp` in Hermes (or start a new session) and ask it to check Mixar's status. The `/mcp` picker lists the server as `plugin:mixar:mixar`, where you can switch single tools off, reconnect it or disable it. If no Mixar tools appear, `logs/mcp-stderr.log` under the Hermes home (`~/.hermes` by default; `%LOCALAPPDATA%\hermes` on Windows) says why.

The tools appear under the `mixar` server, for example `mcp__mixar__scene_overview` and `mcp__mixar__execute_bpy_script`. [Setup and troubleshooting](skills/mixar/references/setup.md) covers first-run setup and the failure messages.

## Tools

Mixar Desktop 4.5.10 lists these 115 tools on this connection (112 when interface control is off). The list comes from the running Mixar app and can change between Mixar releases; [docs/qa/0.3.0/tools-list.json](docs/qa/0.3.0/tools-list.json) is the full response, with each tool's schema and annotations. Hermes adds four helpers of its own for MCP resources and prompts (`list_resources`, `read_resource`, `list_prompts`, `get_prompt`).

- **Credits:** only the tools with a price below cost Mixar credits; every other tool is free. Prices are billed Mixar credits as of 17 December 2026 (see [Credit prices](#credit-prices)).
- **Changes the project:** "No" tools are marked read-only and leave the project as it is. Image tools are not marked read-only because they can store an image reference.
- **Runs code:** only `execute_bpy_script` runs code that Hermes writes. Every other tool runs Mixar's own built-in code.

### Connection and account

| Tool | What it does | Credits | Changes the project | Runs code |
|------|--------------|---------|---------------------|-----------|
| `mixar_status` | Check that Mixar is open, signed in and connected, and which scene tab this connection uses. | Free | No | No |
| `mixar_ui_context` | Show whether Mixar's interface is ready, and choose which running Mixar app and scene tab this connection uses. | Free | Only which app and tab this connection uses | No |
| `mixar_ui_observe` | Read the visible Mixar controls and regions. Listed only when **Let AI apps control Mixar's interface** is on. | Free | No | No |
| `mixar_ui_act` | Click, type or drag on one observed Mixar control. Listed only when interface control is on. | Free | Yes: whatever the control does | No |
| `mixar_ui_wait` | Wait for a visible control to appear or disappear. Listed only when interface control is on. | Free | No | No |
| `mixar_ui_call_status` | Check the result of an earlier interface action without repeating it. | Free | No | No |
| `mixar_call_status` | Check the result of an earlier tool call without repeating it or charging again. | Free | No | No |
| `mixar_tool_catalog` | List the tools on this connection by area, with a one-line summary and price. | Free | No | No |
| `mixar_credit_balance` | Show the account's Mixar credit balance. | Free | No | No |
| `mixar_tool_quote` | Show a tool's configured credit price (queued jobs are priced from their model and parameters). | Free | No | No |
| `mixar_guide` | Read Mixar's playbook for building, generating, materials, environments and delivery. | Free | No | No |
| `search_documentation` | Search Mixar's and Blender's documentation. | Free | No | No |

### Scene tabs and projects

| Tool | What it does | Credits | Changes the project | Runs code |
|------|--------------|---------|---------------------|-----------|
| `mixar_scenes` | List the open scene tabs. | Free | No | No |
| `mixar_scene_new` | Open a new scene tab and work in it. | Free | Yes: adds a tab | No |
| `mixar_scene_switch` | Switch this connection to another open scene tab and show it. | Free | Only which tab is shown | No |
| `mixar_scene_close` | Close a scene tab; a tab holding objects closes only with `contents: "discard"`. Its chat moves to History. | Free | Yes | No |
| `mixar_projects` | List recent project files and whether the open file has unsaved changes. | Free | No | No |
| `mixar_project_open` | Open a recent project in place of the open file. | Free | Yes | No |

### Read the scene

| Tool | What it does | Credits | Changes the project | Runs code |
|------|--------------|---------|---------------------|-----------|
| `scene_overview` | Summarise the open scene: objects, camera, units and sizes. | Free | No | No |
| `scene_hierarchy` | List every object with its children and materials. | Free | No | No |
| `roots` | List the top-level objects. | Free | No | No |
| `children` | List one object's direct children. | Free | No | No |
| `descendants` | List everything under one object. | Free | No | No |
| `ancestors` | List an object's parent chain. | Free | No | No |
| `describe_object` | Describe one object: type, collection, parent and children. | Free | No | No |
| `get_object_details` | Show named objects' bounds, transforms, mesh statistics, materials, modifiers and other details. | Free | No | No |
| `list_scene_meshes` | List mesh objects by their stable names, for mesh jobs such as retopology or rigging. | Free | No | No |
| `inspect_assembly` | Inspect a grouped asset as one assembly. | Free | No | No |
| `measure_groups` | Measure collections: object count and bounding box in metres. | Free | No | No |

### Check and look

| Tool | What it does | Credits | Changes the project | Runs code |
|------|--------------|---------|---------------------|-----------|
| `inspect_geometry` | Measure contact, resting and clearance between objects. | Free | No | No |
| `inspect_spatial_constraints` | Check support, mounting or clearance between existing objects. | Free | No | No |
| `render_viewport` | Capture an image of the scene for checking. | Free | Stores an image reference | No |
| `view_image` | Show stored captures, renders and Moodboard images again. | Free | Stores an image reference | No |
| `inspect_uv_map` | Show a mesh's UV layout as an image. | Free | Stores an image reference | No |
| `inspect_mesh_seams` | Show a mesh's UV seams as an image. | Free | Stores an image reference | No |

### Build and edit

| Tool | What it does | Credits | Changes the project | Runs code |
|------|--------------|---------|---------------------|-----------|
| `execute_bpy_script` | Run a Python script that Hermes writes inside Mixar to build or change the scene. See [Disclosure](#disclosure) for what the script can reach. | Free | Yes | **Yes: Python that Hermes writes** |
| `move_groups` | Move whole collections together. | Free | Yes | No |
| `place_camera` | Create, position and aim a camera, and make it the render camera. | Free | Yes | No |

### Assets

| Tool | What it does | Credits | Changes the project | Runs code |
|------|--------------|---------|---------------------|-----------|
| `search_asset_library` | Search the user's own 3D asset library by appearance. | Free | No | No |
| `list_library_assets` | List the user's library assets. | Free | No | No |
| `append_library_asset` | Add one library asset to the scene. | Free | Yes | No |
| `list_terrain_assets` | List ready-made vegetation and rock assets. | Free | No | No |
| `import_terrain_asset` | Add one vegetation or rock asset to the scene. | Free | Yes | No |

### Materials and paint layers

| Tool | What it does | Credits | Changes the project | Runs code |
|------|--------------|---------|---------------------|-----------|
| `create_layered_material` | Generate a layered PBR material with an AI provider and apply it to the named meshes or material slots. | 1 | Yes | No |
| `get_paint_channels` | List the channels (base colour, roughness and so on) of an object's paint material. | Free | No | No |
| `get_paint_layer_stack` | List an object's paint layers, masks and visibility. | Free | No | No |
| `set_paint_layer_parameters` | Change a paint layer's settings. | Free | Yes | No |
| `set_layer_channel_override` | Set one channel of a paint layer to a fixed value. | Free | Yes | No |
| `toggle_layer_visibility` | Show or hide a paint layer. | Free | Yes | No |
| `remove_paint_layer` | Remove a paint layer. | Free | Yes | No |

### Moodboard

| Tool | What it does | Credits | Changes the project | Runs code |
|------|--------------|---------|---------------------|-----------|
| `list_moodboard_images` | List Moodboard images and videos. | Free | No | No |
| `inspect_moodboard_image` | Open a Moodboard image to look at it. | Free | Stores an image reference | No |
| `view_moodboard_video` | Watch a Moodboard video. | Free | Stores an image reference | No |
| `crop_moodboard_image` | Crop part of a Moodboard image into a new image. | Free | Yes | No |
| `arrange_moodboard_grid` | Arrange Moodboard images in a grid. | Free | Yes | No |
| `export_moodboard_images` | Save Moodboard images to files on your computer. | Free | Writes files | No |

### AI generation: options and queue status

Every `queue_<job>` tool below has a `get_<job>_params` lookup that reads the job's availability, live models, defaults and per-model parameters without submitting anything. All of these are free and read-only.

| Tool | What it does | Credits | Changes the project | Runs code |
|------|--------------|---------|---------------------|-----------|
| `get_image_gen_params`, `get_image_upscale_params`, `get_brush_gen_params`, `get_layer_mask_params`, `get_depth_to_image_params` | Options for the image jobs. | Free | No | No |
| `get_model_3d_params`, `get_tripo_smart_segment_params`, `get_image_to_3d_params`, `get_hunyuan_rapid_params` | Options for the 3D model jobs. | Free | No | No |
| `get_retopology_params`, `get_tripo_uv_params`, `get_tripo_texture_params`, `get_tripo_segment_params`, `get_hunyuan_part_params`, `get_hunyuan_uv_params`, `get_mat_gen_params` | Options for the jobs that change an existing mesh or material. | Free | No | No |
| `get_tripo_rig_params`, `get_tripo_retarget_params` | Options for rigging and preset animation. | Free | No | No |
| `get_video_gen_params`, `get_video_upscale_params`, `get_world_labs_params` | Options for video and splat worlds. | Free | No | No |
| `find_animation_presets` | Rank the preset animations that fit a Tripo-rigged character. | Free | No | No |
| `get_all_queue_status` | Show every generation queue: each job's state, errors and imported objects. | Free | No | No |
| `poll_generation` | Show one job type's queue once. | Free | No | No |
| `get_generation_concurrency` | Show the queue limits for pacing a batch. | Free | No | No |

### AI generation: queue tools

Each queue tool submits one job to Mixar's generation queue and returns at once; the result lands in the Moodboard or the scene when the job finishes. Prices are per job; where a range is shown the price depends on the model and settings.

| Tool | What it does | Credits | Changes the project | Runs code |
|------|--------------|---------|---------------------|-----------|
| `queue_image_gen` | Generate or edit Moodboard images (GPT Image or Nano Banana models). | Hermes counts 1–37 (one image at the default 1K size: GPT Image 1–37 by quality and shape, Nano Banana 17). Worst case 706: each extra image costs the same again (up to 4), and 2K–8K output, GPT reference images and batch upscales cost more | Yes: adds Moodboard images | No |
| `queue_image_upscale` | Upscale a Moodboard image (Topaz). | 10–38 by output size | Yes: adds a Moodboard image | No |
| `queue_brush_gen` | Generate a brush texture. | 17 | Yes | No |
| `queue_layer_mask` | Generate a mask for a paint layer. | 17 | Yes | No |
| `queue_depth_to_image` | Generate a Moodboard image from the scene's depth. | 12 per image, 1–4 images | Yes: adds Moodboard images | No |
| `queue_model_3d` | Build a textured 3D model from a Moodboard image and import it. | 36–144 by model: Trellis 36, Tripo v3.1 48, Tripo low 60, Hunyuan 72, Tripo quad and Meshy 144 | Yes: adds a mesh | No |
| `queue_tripo_smart_segment` | Build a part-separated 3D model from an image. | 102 | Yes: adds meshes | No |
| `queue_retopology` | Retopologize a mesh. | 60–72 | Yes: adds a mesh | No |
| `queue_tripo_uv` | Unwrap a mesh's UVs and remap its textures. | 40 | Yes | No |
| `queue_tripo_texture` | Texture an untextured mesh, importing a textured copy. | 60 | Yes: adds a mesh | No |
| `queue_tripo_segment` | Split a mesh into parts. | 48 | Yes: adds meshes | No |
| `queue_tripo_rig` | Rig a character mesh. | 24–36: Meshy 24, Tripo 36 | Yes | No |
| `queue_tripo_retarget` | Apply preset animations to a Tripo rig. | 12 per animation, up to 5 per job | Yes: adds actions | No |
| `queue_video_gen` | Generate a Moodboard video. Only when the user asked for one. | Hermes counts 48–284 (one clip at the model's default length and resolution, 5 s: MiniMax H3 Max 48, MiniMax H3 78, Seedance 720p 284). Worst case 4,614: longer or sharper clips cost more (MiniMax H3 30–365, Seedance 107–4,614), and reference videos are billed by their length | Yes: adds a Moodboard video | No |
| `queue_video_upscale` | Upscale a Moodboard video. Only when the user asked for it. | Hermes counts 84–474 (a 5-second source, any output tier and creativity). Worst case 1,896: about 17–95 per second of source video, up to 20 s | Yes: adds a Moodboard video | No |
| `queue_world_labs` | Generate an explorable Gaussian splat environment with a collider. Only when the user asked for one. | 151 | Yes: adds a splat and a collider | No |
| `detect_turnaround_views` | Split a character sheet into labelled view crops for one multi-view 3D job. | 1 for the detection; the 3D job is billed when queued | Yes: adds Moodboard crops | No |
| `queue_image_to_3d` | Build a Hunyuan Pro model from an image. Currently disabled in Mixar's catalog. | 72 | Yes: adds a mesh | No |
| `queue_hunyuan_rapid` | Build a rapid Hunyuan model. Currently disabled. | 24 | Yes: adds a mesh | No |
| `queue_hunyuan_part` | Generate Hunyuan mesh parts. Currently disabled. | 24 | Yes: adds meshes | No |
| `queue_hunyuan_uv` | Unwrap a mesh with Hunyuan. Currently disabled. | 12 | Yes | No |
| `queue_mat_gen` | Generate a procedural material. Currently disabled. | 6 | Yes | No |

### Render and export

| Tool | What it does | Credits | Changes the project | Runs code |
|------|--------------|---------|---------------------|-----------|
| `render_scene_image` | Render a still image with Mixar's renderer. It appears in Moodboard. | Free | Yes | No |
| `render_scene_video` | Render the scene's animation to an MP4 video. It appears in Moodboard. | Free | Yes | No |
| `export_scene` | Export the scene or named objects to a file for Unreal, Unity, Godot, the web, AR or 3D printing, and check the file. | Free | Writes a file | No |
| `export_asset` | Export an asset package: mesh, textures and a manifest. | Free | Writes files | No |

### Operation history

| Tool | What it does | Credits | Changes the project | Runs code |
|------|--------------|---------|---------------------|-----------|
| `list_operations` | List recent recorded operations in the scene. | Free | No | No |
| `get_operation` | Show one recorded operation, including its script when saved. | Free | No | No |
| `operations_for_object` | List the operations that affected an object. | Free | No | No |
| `operation_history_summary` | Summarise the agent and manual operations in the scene. | Free | No | No |

### Saved preferences

| Tool | What it does | Credits | Changes the project | Runs code |
|------|--------------|---------|---------------------|-----------|
| `list_rules` | List the user's saved preferences. | Free | No | No |
| `add_rule` | Save a standing preference the user asks for. | Free | Yes: saved preferences | No |
| `update_rule` | Change a saved preference. | Free | Yes: saved preferences | No |
| `remove_rule` | Delete a saved preference. | Free | Yes: saved preferences | No |

### Credit prices

The prices above are what Mixar charges, in credits, on 17 December 2026. They come from Mixar's public price list (`https://api.mixar.app/api/v1/plans/feature-credit-costs`, base costs), the live model lists that `get_<job>_params` returns, and the job pricing rules of Mixar's backend (per image, per second, per output size or per animation), with Mixar's generation markup (1.2) applied. `mixar_tool_quote` confirms `create_layered_material` at 1 credit; for queue tools it reports that the job is priced when it is queued. `plugin.json` declares the same ranges to Hermes, except for `queue_image_gen`, `queue_video_gen` and `queue_video_upscale`: their worst cases pass Hermes's 500-credit limit on their own, so `plugin.json` declares a typical call for them (the "Hermes counts" range above). Mixar can change its prices without a plugin release; each call's result reports what it actually charged.

## Disclosure

Read this before installing.

- **Runs code from the installed Mixar app.** `bin/mixar-mcp` executes `~/.mixar/connector/mixar-mcp` (on Windows, `bin/mixar-mcp.cmd` runs `%USERPROFILE%\.mixar\connector\mixar-mcp.cmd`) with `--generation-operations`, a launcher the Mixar desktop app writes for the current user, which runs Mixar's bundled `mcp.py` on Mixar's embedded Python. The plugin ships no binary and downloads nothing.
- **Arbitrary Python inside Mixar.** `execute_bpy_script` runs Python that Hermes writes in the Mixar process with your privileges. Mixar's own checks block `os`, `pathlib`, `sys`, `subprocess`, `socket` and `threading` and limit the script's own file writes to the temporary folder, but the script can read any file your account can read, save and export files through Blender's operators, and import Mixar's own modules. A loopback connection is not a sandbox.
- **Scripts can reach paid generation.** Among Mixar's modules a script can import is the code that queues generation jobs. A job started that way is billed at its normal price, and Hermes does not count it, because Hermes prices tools and `execute_bpy_script` is free. The skill tells Hermes to generate only through the queue tools.
- **Can start Mixar.** A tool call made while Mixar is closed may open the installed Mixar app. Listing tools never does.
- **Mixar stays open.** If a tool call opened Mixar, it keeps running after Hermes exits; quit it like any other app.
- **Network calls through Mixar.** The launcher talks to the desktop app over loopback with a per-launch bearer token. The desktop app forwards calls to Mixar's backend (`api.mixar.app`) under your signed-in account.
- **Prompts and images go to AI providers.** For a generation, Mixar's backend passes the prompt, reference images and relevant scene context to the AI provider that runs the chosen model (such as OpenAI, Anthropic, Google, fal.ai, Replicate, Tripo, Meshy or World Labs). Mixar does not use them to train AI models.
- **Diagnostic records.** Mixar's backend records each MCP tool call (its inputs, including prompts and scripts, and its results) for troubleshooting and service improvement. It deletes these records within 30 days of collection and their backup copies within 7 days. This is separate from **Share Usage Data**.
- **Spends Mixar credits.** The `queue_<job>` tools, `detect_turnaround_views` and `create_layered_material` cost Mixar credits from your account; every other tool is free. The plugin declares each one's credit range to Hermes, which names the cost in its approval prompts and asks for an explicit yes before a chat passes 500 Mixar credits (it counts each call at the top of its range). For image generation, video generation and video upscaling, Hermes counts only a typical call (one image at the default size, a clip at the model's default length and resolution, a 5-second source), so a larger call can cost more than Hermes counts; the skill tells Hermes to state the expected cost and ask you first before such a call.
- **No stored credentials.** The plugin and the launcher never hold your Mixar token; the desktop app attaches its own login to each call.
- **Reads outside the plugin.** The launcher reads `~/.mixar/` (its record, the saved tool list and the discovery records of running Mixar apps); `bin/mixar-mcp` reads `~/.mixar/connector/installation.json` to check that the installed Mixar has the per-operation catalog.
- **Usage data.** The plugin sends none. Mixar's own desktop usage analytics are on by default, exclude prompts, file names and scene content, and can be turned off under **Edit → Preferences → System → Privacy → Share Usage Data**.
- **Developer override.** If `MIXAR_MCP_LAUNCHER` is set (in your shell or the Hermes `.env`), the plugin runs the program it names instead of Mixar's launcher. Leave it unset unless you are testing a Mixar build.
- **No self-update.** Updates arrive only as a new pinned commit in the Hermes plugin catalog. Mixar itself updates through its own updater, outside this plugin.

Full details are in the [Mixar Privacy Policy](https://www.mixar.app/legal/privacy-policy).

## Platforms

| Platform | Where Hermes looks for Mixar | Version check | Launcher the plugin starts |
|----------|------------------------------|---------------|----------------------------|
| macOS | `Mixar.app` in `/Applications` or `~/Applications` | the app's `Info.plist` | `~/.mixar/connector/mixar-mcp` |
| Windows | the Mixar entry in installed apps (`mixar.exe` in its install folder: `%LocalAppData%\Programs\Mixar` for the default per-user install, `%ProgramFiles%\Mixar` for all users), or `mixar.exe` in either folder | the installed-apps entry | `%USERPROFILE%\.mixar\connector\mixar-mcp.cmd` |
| Linux | a `mixar` command on `PATH`, or the launcher Mixar writes on first run | none at install (presence only); the launcher refuses a Mixar without the per-operation catalog | `~/.mixar/connector/mixar-mcp` |

`mcp.json` holds one command, `./bin/mixar-mcp`. On macOS and Linux it is the POSIX shell script; on Windows the MCP SDK Hermes uses resolves the same command through `PATHEXT` to `bin/mixar-mcp.cmd`. Mixar for Linux is a portable archive with no fixed install folder, so open Mixar once before installing the plugin, or put its `mixar` executable on your `PATH`.

## Development

```bash
hermes plugins validate /path/to/hermes-mixar --install-deps
hermes plugins doctor /path/to/hermes-mixar
```

The **Launcher shim** workflow (`.github/workflows/launcher-shim.yml`) starts `bin/mixar-mcp` the way Hermes does against a stub Mixar launcher on macOS, Windows and Ubuntu runners. The stub serves only when started with `--generation-operations`, and the workflow checks the refusals for a missing launcher and for an installation record without `generation_operations_v1`.

Two optional variables point the package at a development or QA build of Mixar. Set them in your shell or the Hermes profile's `.env`:

- `MIXAR_MCP_LAUNCHER`: another launcher, for example a source build's. The installation record check is skipped; the launcher still gets `--generation-operations`.
- `MIXAR_MCP_DISCOVERY_DIR`: another discovery folder for running Mixar apps.

`VERIFICATION.md` records what has been checked and what has not.

## License

MIT. See `LICENSE`. Mixar itself is a separate product under its own license.
