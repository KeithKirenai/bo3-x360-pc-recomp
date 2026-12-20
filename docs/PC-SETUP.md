# Windows PC Setup & Launcher — Call of Duty: Black Ops III

Build and play the native Windows x86-64 (Vulkan) port of *Call of Duty: Black Ops III* (Multiplayer and Zombies) from your own Xbox 360 copy.

> **Bring Your Own Files.** This repository contains no game data, executables, or generated code. Never share `out\pc-bo3\`, `bo3\`, or `ppc_bo3*\`.

## Requirements

- **Windows 10 / 11 (64-bit)** with a Vulkan-capable GPU and current drivers
- **~25–35 GB free disk space** during build (no Visual Studio Build Tools needed — portable `llvm-mingw`, CMake, Ninja, and Python are downloaded automatically into `.toolchain\`)
- **Your own Xbox 360 *Black Ops III* files:**
  - `Content\0000000000000000\4156091D\` containing **Title Update 5** (`000B0000`) and **Compatibility Packs 1 & 2** (`00000002`, plus optional map packs such as *The Giant* and *Awakening*)
  - Your **disc image (`.iso`)** *or* your **Games on Demand (GOD) folder (`00007000\`)** inside `4156091D\`

## Option 1: One-Click GUI Installer (Recommended)

1. Double-click **`Install-BO3-PC.cmd`** in the repository root.
2. Select your **`4156091D`** folder.
   - The installer automatically checks for TU5 (`000B0000`), Compatibility Packs (`00000002`), and a GOD container (`00007000`).
   - If you use an `.iso` instead of GOD, pick it with **Browse .ISO**.
3. Choose **Multiplayer + Zombies** (or either one), leave **Create Desktop shortcut** checked if desired, and click **Install & Build PC Version**.
4. Wait for the build to complete (typically 10–15 minutes on a first run), then click **Open PC Launcher**.

## Option 2: Command-Line Setup

```powershell
# Using a 4156091D folder that includes GOD (00007000)
setup\setup.cmd -Game bo3 -Build pc -Dlc "C:\path\to\4156091D"

# Using a separate .iso disc image
setup\setup.cmd -Game bo3 -Build pc -Iso "C:\path\to\bo3.iso" -Dlc "C:\path\to\4156091D"
```

Pass `-Title sp` for Multiplayer only, `-Title mp` for Zombies only, or `-Yes` to accept defaults non-interactively.

## Playing & Configuring (`BO3Launcher.ps1`)

Start the game from the Desktop shortcut or **`out\pc-bo3\Play Black Ops III.cmd`**.

- **Graphics presets:** *Potato (360p)*, *Low (540p)*, *Console (720p)*, *Balanced (120)*, and *Best (1440p)*
- **Low-end options:** Base render resolution down to `640x360`, fixed or dynamic 3D scene scale down to `35%` (while keeping the HUD sharp), FPS caps down to `20`, shadows off, MSAA off, texture cache budget down to `64 MB`, async shader compilation, and busy-wait yield sleep
- **Live options (`[LIVE]`):** Keep the launcher open while playing—clicking **Apply / Save** updates `.env` and the running game reloads supported options within ~0.5 s:
  - `MW2_FPS_LIMIT` / `MW2_FPS_AUTO`
  - `MW2_SHADOWS`
  - `MW2_SHARPEN`
  - `MW2_TEXTURE_BUDGET_MB`
  - `MW2_MOUSE_SENSITIVITY`
- **In-game hotkeys:**
  - `F8` — Toggle borderless fullscreen / windowed
  - `F2` — Release / recapture the mouse cursor
  - `Alt+Tab` — Automatically releases the mouse

Logs are written to `out\pc-bo3\bo3.log` (or whichever file `MW2_LOG_FILE` names in `.env`).
