# Call of Duty: Black Ops II: bring-up

Treyarch's game of 2012 on the T6 engine, its Xbox 360 build (title `415608C3`), from the disc's executables:
`default.xex` (the campaign) and `default_mp.xex` (the multiplayer **and** Zombies: one program for both; there is
no third executable). This is the log of what was found, what was done and what has been seen. A statement is
**verified** (run, with what was seen), **derived** (read out of the disc or the executables, not run) or **open**.

Released in v0.1.0: `tools/release/release.py` names it in `GAMES`, and its
mirror is [yassinsolim/bo2-recomp](https://github.com/yassinsolim/bo2-recomp)
(from `README-BO2.md`). The mirror is squashed (one commit for each sync:
this game's bring-up history is not public). Nothing from the disc or the
DLC is in the repository: `bo2/`, `ppc_bo2/`, `ppc_bo2_mp/` and the switch
tables are git-ignored (`tools/check_no_game_files.py`). The recompiler's
logs, run logs, dumped frames and pictures named below are kept by the
project outside the repository. Built the way Ghosts is
beside Advanced Warfare: `BO1_TITLE` (the Treyarch platform rules: kernel variables, heap layout, virtual base,
audio callback) with `BO2_TITLE` (and `_MP`) for what is its own.

## Where it stands

| Stage | State | Evidence |
|---|---|---|
| Both executables recompiled | **verified** | 34,479 and 39,699 functions; the recompiler ran to the end; 0 switch errors after the corrections below |
| Campaign library and runtime build, link | **verified** | `pc\bo2.exe` (34 MB); the multiplayer's `pc\bo2mp.exe` (37 MB) built too |
| Campaign boots from the disc image in place, no title update | **verified** | five runs, 60 to 240 s, no unimplemented import reached, 58 to 61 presents a second throughout |
| Start-up films (`dolby`, `treyarch`, `intro`) | **verified** | `shots\boot1_1920.png`, `boot1_3480.png`; see "What the pictures prove" |
| The title's own menus, first-run dialogs and the campaign menu, over the front end's 3D background | **verified** (drawn; the background first washed out, right after stop 5) | `shots\boot4_007920.png` (before), `boot6_006000.png` (after) |
| A level in play: `devmap angola` from the console | **verified**: the level loads, its opening scene plays in the engine, textured, and after the scene (`start` skips it) the player has the weapon and the HUD (ammunition, compass), with enemies on the field, at 55 to 60 presents a second | `shots\boot5_011400.png` (before stop 5), `boot6_009900.png`, `boot6_011700.png`, `boot7_014100.png`, `boot7_017400.png` (after) |
| Multiplayer and Zombies executable (`bo2mp.exe`): boots, front end, a local match with bots on a disc map | **verified** (below) | `shots\mp1_menu.png`, `shots\mp4_sheet.png` |
| Zombies mode and the start of TranZit (`zm_transit`) | **verified** (below): one launch-data byte picks the mode | `shots\zm4_sheet.png`, `shots\zm4_c.png` |
| The first Android build (`bo2`) on the AYN Thor | **verified** (5 Dec 2026): the launcher's three entries, the campaign's `angola`, `mp_raid` with bots and TranZit play at about 100 frames a second, no `[e]` line; touch look was not yet wired in this build | "The Android flavour" below |
| The DLC packs without the title update | **verified: they do not play** (the disc executable closes both packs tried: `823A3FD8`) | "The DLC packs without the title update" below |
| Title update 18's executables (the update's patches applied to the disc's) | **verified on Windows** (5 Dec 2026): both recompile and run from the disc executable plus the owner's update package in the dlc folder: the multiplayer's menu, a bots match on `mp_raid`, TranZit to its game over, the campaign's first mission; **Revolution's `mp_hydro` and Nuketown 2025's `mp_nuketown_2020` play**; **the touch look (13 of 13 turns within 0.1 degree in the campaign, a match and Zombies), the field of view at 65 and 90 and the sights' zoom scale are the disc's, measured**; the frame limit holds 45, 60 and 90 and gives 60 for 30 (as the disc's); the app flow's declarations (kit, update need, ABI records) are on the branch and tested on the PC, and **run on the AYN Thor** (next row) | "Title update 18" below |
| Title update 18 in the app, on the AYN Thor. **The owner's decision: the disc's version is the default; title update 18 is an optional step for the map packs, never required** | **verified** (5 Dec 2026): the app built the disc's two libraries (336.6 s) and, once the package was added in Add DLC, the update's two (360.7 s) by itself on the phone; the update's multiplayer, Zombies and campaign play at 108 to 112 frames a second with no `[e]` line, six touch drags land within 0.0002 degree, **Revolution's `mp_hydro` and Nuketown 2025's `mp_nuketown_2020` load and play with bots at about 100 frames a second**. **Not shown**: the packs' maps in the in-game list, the other packs, other phones, a damaged or wrong-game package | "Title update 18, run on the AYN Thor" below |
| First-release Android suite on the AYN Thor | **verified** (8–9 Dec 2026, candidate `5ea60979`): Pyrrhic Victory, Raid with six bots and TranZit pass at 114.4, 110.7 and 107.8 FPS | Thor first-release suite |
| Campaign on the Retroid Pocket Flip 2 | **verified** (`4a040b7c20`): 8,560 s of world frames with no GPU faults logged | Release-candidate logs; gameplay confirmed by logs, not by visual review |
| Playability on Skyth K56 | **verified**: 8 to 10 FPS with the default preset, too slow to play | [Supported devices and what to expect](https://github.com/yassinsolim/bo2-recomp#supported-devices-and-what-to-expect) |

## The recompile

`recomp.sh` (in the work folder; the pipeline of the CoD2 and CoD3 bring-ups with one step added) runs
XenonAnalyse, the intext tables, the recompiler three times (a first pass, the bounds fix, a second pass, the
counting-branch extents, the extra instructions, a third), the shared header and the kernel stubs.

| | campaign | multiplayer and Zombies |
|---|---|---|
| Functions | 34,479 | 39,699 |
| Source files | 140 | 160 |
| Jump tables | 222 | 240 |
| Switch errors, first run | 735 at 32 sites | 827 at 37 sites |
| Leaf extents | 30, then 4 counting branches | 34, then 4 |
| Switch errors, last run | 0 | 0 |
| Stepped-over instructions | 441 (15 kinds) | 437 (14 kinds) |
| Kernel imports stubbed | 15 of 252 | 52 of 313 |

The stops, in the order they came, each with its cause:

1. **A label the library names and no function holds** (`use of undeclared label`): a counting branch (`bdnz`)
   that leaves its function, as Advanced Warfare's did. The four sites per executable (campaign `8247D1A8`,
   `82537F20`, `82537F68`, `82537F80`; multiplayer `824EFD18`, `8261B3F8`, `8261B440`, `8261B458`) are found by
   `tools/ctr_branch_extents.py`, which `recomp.sh` loops until it prints nothing.
2. **Instructions the recompiler steps over**: the general set (`PPC_EXTRA_GENERAL`) covers all but seven functions
   of the campaign's, which `tools/extra_instructions.py` and `runtime/recomp/ppc_extra_instructions.cpp` now carry
   in a `BO2_TITLE` block (`vpkuwus128`, `vpkuhus128`, `vnor128`, `vrfip128`, `vsl`, `vcmpgtuw`, `stvebx`, `lvehx`).
3. **The runtime's heap**: the campaign's image and function table end past `0x85000000`; the static assertion in
   `guest_memory.cpp` names it. The heap starts at `0x86000000` as Black Ops', Advanced Warfare's and Black Ops
   III's do, which `BO1_TITLE` brings.
4. **`T_DATA_DeviceTable` and the five other entries content.cpp reads**: zero in the block, as in the others'
   ("not derived for this title; the code that reads each checks for zero").
5. **Streamed images drawn as coloured noise** (the level's first run, the front end's washed-out background):
   the pool moves an image with a GPU copy whose draw writes by memory export, which our shaders drop; the
   function is found by the export's constant (`0x4B021A01`, one function per executable), `(destination, source,
   size, flags)` with Black Ops III's flags (`& 0x1F8`, `& 8`: the striped second copy). `T_Image_FlushMove` in the
   block (campaign `826BA690`, multiplayer `827C9910`) and the striped branch of `image_move.cpp` for this title:
   the copy is made on the CPU at the copy draw. **Verified**: the level's characters, terrain and sky, and the
   front end's room (dark, with a lit globe), are drawn right after it, and were noise or white before.

## The title blocks (`runtime/title.h`)

**verified** in the first run (the title's start, its presents, its console commands): the entry point, the kernel
records, the present function, the progress block and `Cbuf_AddText`. **derived** (found by the shipped titles' functions, or by
what they do; no run has called them yet): the rest.

| Entry | Campaign | Multiplayer | How |
|---|---|---|---|
| `T_Com_Error` | `823574D8` | `8239E348` | the variadic function with 567 callers that leaves by `longjmp` |
| `T_Cbuf_AddText` | `82350A20` | `82393F28` | Black Ops' first sixteen instructions, 74 callers; its commands run (`MW2_TRACE_CBUF`) |
| `T_D3D_Present` | `8257E590` | `821211A0` | the one caller of `VdSwap`; **verified**: 3,492 swaps in 60 s |
| `T_D3D_ArenaWait` | `825790D0` | `82110358` | Black Ops' word for word; the multiplayer's is a candidate |
| `T_Image_FlushMove` | `826BA690` | `827C9910` | the one function with the memory export `0x4B021A01`; **verified** in the campaign (stop 5) |
| `T_DEV_PresentInterval`, `T_DEV_ProgressBlock` | 14000, 11024 | the same | the device layout is Ghosts' |
| kernel records | `0x820007AC`, `0x820008E4`, `0x82000804` | `0x820008C8`, `0x820009B8`, `0x82000834` | the import records of the time stamp bundle, the debug monitor and the module handle |
| `T_AimAssist_UpdateInput` | `8210AE90` | `8214DF50` | Black Ops' `82139268` and `82167BD8` with the offsets moved; the one function of each executable that begins by copying its input's +4 and +16 to its output's +0 and +4; one caller, `CL_GamepadMove` (`821DC710`, `82208118`); **verified** (the touch hooks, below) |
| `T_AimAssist_TurnByStick` | `82109668` | not hooked (`8214C788`), as in Black Ops' multiplayer | Black Ops' `82137E68` with the offsets moved: the first call of the function above; **verified** in the campaign |
| `T_DATA_AimStates`, stride, in use, `T_AIM_TURN_RATE_SCALE` | `0x82841E10`, 4816, +108, +204 | `0x82955300`, 4816, +108, +204 | what the two functions above index by the local client; +204 read in play: 1.0000 from the hip, 0.6502 and 0.7320 down a sight |
| `T_AIM_STICK_REST` | +4804 of the state | none | the campaign's own call after the turn rates (`82109918`), which turns a linked view back once the stick has rested 0.1 s; **verified** on the opening ride |
| `T_CG_ViewFov` | `8214FE00` | `8215C188` | the one reader of `cg_fovScale` (its pointer at `83B12870`, `82A71384`); **verified** |
| `T_CG_SetViewFov` | `821501D0` | `8215C5F0` | Black Ops' `CG_CalcFov` (`82170F78`, `821ADB00`) with a helper between (`82150070`, `8215C468`); **verified** |
| `T_AimAssist_FovScale` | `82108D88` | `8214BE30` | Black Ops' `82137608` and `82166400` with the offsets moved: the writer of the state's +204; **verified** |
| `T_DATA_CgArray`, `T_CG_STRIDE`, `T_CG_ZOOM_SENSITIVITY` | `0x83B11488`, 0, `0xB9A6C` | `0x82A6FC94`, `0x85900`, `0x681AC` | the pointer the field of view's functions load; the campaign has one cg |

Not in the block yet: the unlock-all and the first-run entries (the list is under the touch hooks, below). Register
helpers, `setjmp` and `longjmp` are in `config\BO2.toml` and `BO2MP.toml`.

## First boot (campaign), a Windows run with no window from a fresh save folder

`pc\bo2.exe game\default.xex game` with `MW2_DISC_IMAGE` the ISO, `MW2_WINDOW=0`, frames dumped every few
seconds. The files come out of the disc image in place (XDVDFS, partition base `0x2080000`); `pc\game` holds the two
executables alone.

- **boot1** (60 s): 3,492 presents (60 a second after the first two), 184,642 draws (52.9 a frame), 9 pipelines over
  13 shaders, XMA 19,987 frames decoded on 7 contexts and audio output open; `no unimplemented imports were reached`.
- **boot2, boot4** (150 and 170 s, `start` pressed to skip the films): the films end, the front end loads (a
  twelve second stall with no present, from 26 s), then the title's console runs `playerstart`,
  `loadGump frontend_gump_sf_a`, `select_save_device`, `updategamerprofile`, `cmd mr 16 0 glasses_boot_complete` and
  `cmd mr 16 3 cm_start`, and the menus are on screen: the first-run welcome dialog, the brightness screen (which
  accepts nothing until the slider has been moved: `lx+`, as Modern Warfare's does), the graphic-content question and
  the campaign menu (`shots\boot4_007920.png`). 9,673 frames, 3,059 draws a frame, 314 pipelines over 367 shaders,
  829 textures held (111 MB), 0 evicted, 14 pipeline misses.

### What the pictures prove, and what they do not

The first picture is **not** the renderer's. The three start-up films are **WebM** files, not Bink: with
`MW2_TRACE_FILES=1` the title opens `dolby.webm`, `treyarch.webm` and `intro.webm` from the disc and reads them in
half-megabyte pieces (boot3); the frame at 3,480 is the third, the cutscene. The 400 draws traced from there on are
368 one-vertex point lists, 24 three-vertex rectangle lists and 8 indexed triangle lists, with four pairs of
shaders; the whole of the 60 s run has 13 shaders and 11 textures held. That proves the film path (a WebM
player in the title's own code, which the Switch team's notes say decodes in guest code: the codec was not checked
here; the swaps and the pacing), not the title's geometry, shaders or textures.

The first frames that count for the renderer are the menus' (boot2, boot4): 3,059 draws a frame from 367 shaders and
829 textures, the font and the interface's own drawing, over the front end's 3D background. That background was
**drawn washed out** (white with black outlines) and the first level's models as noise: not the colour table or the
tone map, whose levels are right in the level's frames, but stop 5, the streamed images' moves. After it the front
end's room is dark with a lit globe and the level (boot6: 2,000 and more draws a frame from 600 shaders) is drawn
with its textures. What is not yet judged: the level's lighting and post-processing against the console's, the
first-run screens' flow, and the frame after the first minute of play. The last frame of boot7 is dark and tinted
(a vignette and a brown cast over a night-like field): **open** whether that is the level's own state at that
moment (the player is hurt or in dust) or a fault of the post-process.

## Play checks in `angola` (campaign, `devmap angola` from the console, Windows, disc in place)

**The dark brown frame** at the start of play (boot7) is **transient and scripted, not a render fault**
(`shots\dark1_sheet.png`, 83 frames at 2 s from 240 s, per-frame statistics by `hud.py`): play is bright and orange
(mean luminance 113 to 166, 0 to 4 % dark pixels); the blotches at the corners are the damage overlay and clear by
themselves; the only dark frames are the level's own explosion white-out, a fade to black of 2 to 4 s and the blurred,
dirty recovery after it. The title's vision-set, blur and hurt dvars were **not** read live (no Com_Printf or dvar hook
for this title yet): the verdict is from behaviour.

**Ten minutes of play without a stop** (`play1`, 600 s, a scripted pad: aim, fire, reload, advance, look; 136 frames;
no unimplemented import, no fault in the log). **Verified** from the frames and the log:

- aim down the sight (a sight window in a dark bezel with the target finder's red-and-white highlights; it is the weapon's
  look, not judged against the console's) and fire (muzzle flash; the magazine counts 30, 27, 22, 13, 10, 2, 0);
- reload (the magazine is 30 again and the reserve counts 180, 161, 131, 111, 81, 60: red when low);
- damage (the blood and dirt overlay) and recovery;
- **the first checkpoint** ("Checkpoint Reached" on the screen, `shots\play1_ads.png`) and the save written to the
  saves folder (`savegame.svg`, 280 KB);
- **death and the checkpoint's reload**: the pad's player died five times and each time the title's own
  `loadgame_continue` (seen by `MW2_TRACE_CBUF`) read the save back after a fade to black: the ammunition is the
  checkpoint's again.

**Resume from the menu after restarting the program** (`resume2`, 330 s, state kept): the first-run screens end (welcome,
brightness with the stick, graphic content, audio, safe area: one `a` each), the campaign menu is reached, its first
entry makes the title run `loadgame_continue` and `map savegame.svg` (seen by `MW2_TRACE_CBUF`), and the level comes
back from the save the earlier process wrote: its opening scene, then play with the ammunition counting down
(`shots\resume2_sheet.png`). **Hit markers**: the white X at the crosshair is drawn in three frames of the same run
while firing in the sight (`shots\resume2_cross.png`), and enemies lie on the ground in the frames; a single frame of
an enemy collapsing was not isolated. 15 minutes of play over the two runs, no warning or error line in either log,
58 to 60 presents a second.

**Open** in the play checks: a frame of an enemy falling; whether the save the resume read is the level's first
checkpoint or a later one (the opening scene played again).

**Unjudged, needs a console reference or a traced frame**: in `shots\play1_ads.png` the aimed view through the weapon's
finder has (a) a flat near-black navy surround with no detail and (b) enemy markers drawn as large white blocks with red
hatching that merge into one shape. Both may be the title's own target finder (a dark housing, red diamonds), but a flat
untextured surround and hatched fills are also what a missing texture or a dropped alpha or stencil state look like. To
settle it: the surround's draw (its texture and blend) and the markers' draw (the texture bound, the alpha test).

## The multiplayer and Zombies executable (`bo2mp.exe`, `default_mp.xex`)

- **First boot** (`mp1`, 150 s): 8,816 swaps at 60 a second; the console runs `exec default_mp.cfg`,
  `default_mp_gamesettings.cfg`, `checkforinvites`, `setclientbeingusedandprimary`, `xsigninlivenoguests`,
  `xsigninlive`; the front end draws (the multiplayer's title screen with Xbox LIVE, System Link, Local, Options:
  `shots\mp1_menu.png`); the first entry opens a notice dialog (no LIVE). Two unimplemented imports are reached and
  harmless so far: `XUsbcamCreate` and `XCustomSetAction` (the camera and a custom action).
- **Launch data**: the multiplayer reads 1000 bytes (`XamLoaderGetLaunchData` has one caller, `82456200`, which checks
  a header word of 11 and reads flags at +840 and a byte at +857); the campaign writes them (`823590F8`, `821E4038`:
  the flags with bit 2 set, a mode word at +928 that is 0 or 1, or 2 or 3, a signed-in user's byte at +861). Black
  Ops' rule (992 bytes opening with a 9) is what the runtime gives it without launch data, and the multiplayer
  starts: its menu takes the controller and a match starts.
- **A local match with bots on a disc map** (`mp2` to `mp4`): the Black Ops recipe works as it is
  (`MW2_BOTS=6 MW2_CONTENT_LEVEL=mp_raid`: `xblive_basictraining`, `bot_friends`, `bot_enemies`, `bot_difficulty`,
  `systemlink 1`, `makeLocalClientActive`, `map mp_raid` at the cue `exec default_720p.cfg`). The map loads, the class
  screen is answered with `a` (`cmd mr 16 6 custom0`), the player spawns, moves and fires; the HUD, muzzle flashes,
  impact decals and an explosion are drawn; 50 to 60 presents a second with dips to 30 in the open. **The multiplayer
  needs its own `T_Image_FlushMove` (`827C9910`) as the campaign does**: the first match ran before it was in the
  block and its textures were noise (`shots\mp3_sheet.png`); with it ("image pool: 45,429 blocks moved") Raid is
  textured (`shots\mp4_sheet.png`). Enemy bots on the field were not counted: the frames show red names at the crosshair.

### TranZit (Zombies): verified

- **Zombies is the same executable in another mode, chosen by one byte of the launch data.** The campaign has the
  console commands `startZombies` and `startMultiplayer` (the menu's entries call them; strings at `8201CE40` and
  `8201CE64`, used by `8237D8F0`, `821E5AD0` and `8239B2A0`). Run from the campaign with `MW2_CONSOLE="75:startZombies"` and
  `"75:startMultiplayer"`, each relaunches `default_mp.xex` with 1000 bytes of launch data (the runtime logs them at exit as
  `MW2_LAUNCH_DATA=`): they are the same except for **byte +860: 1 for Zombies, 0 for the multiplayer** (header word 11,
  flags +840, byte +857 and word +928 are zero in both). The first attempts, which did not know that, failed as
  follows: `devmap zm_transit` in the multiplayer's mode ends in **"Exceeded limit of 5200 'xanim' assets"** (the
  multiplayer's common zone and the map's together; Zombies loads `common_zm`, `ui_zm` and `code_post_gfx_zm`), and
  launch data of the right layout with the word at +928 set to 0 to 3 gave the multiplayer's front end.
- **With the Zombies launch data** (`MW2_LAUNCH_DATA` = the hex the campaign wrote; `exec default_zm_gamesettings.cfg`
  runs) the front end is Zombies' ("BLACK OPS II ZOMBIES"), and the console route `makeLocalClientActive`,
  `set systemlink 1`, `set g_gametype zclassic`, `devmap zm_transit` loads TranZit (`loadGump zm_transit_gump_busstation`,
  `loadcommonff`): the player joins ("Connected" on the screen), the HUD shows the points and the pistol's ammunition
  (500 points, 8/32), zombies come and the player is downed; the scoreboard of the mode ("TranZit - Green Run": score,
  kills, downs, revives, headshots) is drawn over the bus's interior, textured (`shots\zm4_c.png`), and the game
  returns to the system link lobby (`shots\zm4_sheet.png`, run `zm4`: 200 s, 60 presents a second, no fatal error; the
  same two harmless unimplemented imports). The first frames of the map are very dark (the depot at night and in
  fog; `shots\zm4_a.png`): **unjudged** against the console's. One sheet of ten seconds of walking outside the bus is
  what would settle it, when a Windows run is next up.
- Not done: more than the start of a game (rounds, a second player, the bus run), and the Zombies packs.
- **Open: why the title's own mode screen never appears.** On the console the first screen offers Campaign, Multiplayer
  and Zombies, and the last two restart into `default_mp.xex`; in our build the campaign goes from the title card to the
  campaign's own menu (Resume or New Story, Options) and the buttons that were tried found no such entry. The commands
  behind the entries exist and work (`startZombies`, `startMultiplayer`), so the launcher can offer the three itself
  (the Android flavour does); why the screen is not shown is not known and was not chased.
- Without a network the multiplayer's front end shows a notice that the server is not available (the Xbox LIVE entry and
  the title's own check at start); Local and System Link are the offline entries.

## The DLC packs without the title update (item 4)

The experiment: `bo2mp.exe` (the disc executable, no title update) with two of the owner's packages unpacked from their
archives into the work folder (`dlc\`, deleted afterwards): **Nuketown 2025** (marker `dlc0.id`, 7 files at its root)
and **Revolution** (marker `dlc1.id`, 175 files). The runtime finds both (`MW2_DLC_DIR`; type 2, title `415608C3`),
the title lists them and mounts `dlc1:` on Nuketown 2025 and `dlc2:` on Revolution (the order the names sort in), and
then **closes both again**, by one function:

- **`823A3FD8`** (the disc multiplayer executable, 260 bytes: the only user of `%s:\%s.id` and
  `%s:\snd_dlc%i.%s.pak`) validates a pack: it opens `<drive>:\dlc<n>.id` and then
  `<drive>:\snd_dlc<n>.<language>.pak`, and a missing file closes the mount (seen with `MW2_TRACE_FILES`).
  - Revolution: `dlc2:\dlc1.id` is found (the marker names it pack 1), `dlc2:\snd_dlc1.english.pak` is **not in the
    package** (its sound is per-language `.sabs` and `.sabl` banks, a later kind), and the mount is closed.
  - Nuketown 2025: the title probes `dlc1.id` to `dlc5.id` and finds none: the pack is `dlc0.id`, which the disc
    executable does not know, and the mount is closed.
- `devmap mp_hydro` and `devmap mp_nuketown_2020` then end in the title's own error dialog (it could not find the
  zone for the map: no pack is mounted), `shots\dlc1_sheet.png`.

So **the packs need the title update, or a patch of this check**; which of the two is the owner's decision, and the
patch was **not built**. What it would be, in the runtime's content layer for this title (`runtime/kernel/content.cpp`,
where Modern Warfare 3's marker table does the like): (1) when the title opens `dlc<n>:\snd_dlc<n>.<language>.pak` on a
pack that lacks it, answer with a placeholder file, so that `823A3FD8` passes; (2) present a pack whose marker is
`dlc0.id` under one of the five markers the disc executable probes (`dlc1.id` to `dlc5.id`), and the same for the Zombies
packs (`dlczm0.id`).

**What is not known about it**, and what a run would have to settle first:

- whether the maps' own fastfiles reference the sound banks the packs carry (`.sabs` and `.sabl`), and what the disc
  executable does with a sound asset it cannot find (a silent map, a warning, or an error that stops the load); the
  disc executable's check asks for the older `snd_dlc<n>.<language>.pak` and nothing in the packs says which sound
  files the disc executable would read instead;
- what the title update changes besides this check: the executable's DLC tables (the packs' names and numbers, the zero
  pack, the Zombies packs, the menu entries `MENU_DLC2` to `MENU_DLC5_MAPS` and what follows them), the asset pool
  limits (the Zombies map `zm_transit` alone already exceeds the xanim pool of 5200 in the multiplayer's mode, above;
  the later packs' Zombies maps may exceed more), and the sound bank format; none of these was compared, because the
  update is not on this PC;
- whether a map's zone pulls in a zone of the update's (the `%s_patch` zones on the disc are the launch day's).

The Zombies packs (`dlczm0.id`, and the zones that follow `%s_patch`) are the same question and were not run: the
Zombies mode now starts (above), but the packs were not tried in it. The unpacked copies of the two packages used here were deleted after the run;
the owner's archives were only read.

## The Android flavour (`bo2`, `com.bo2.recomp`)

Added as one commit of its own (so that it merges with the Call of Duty 2 flavour on `cod2`, which edits the same lists:
`android/app/build.gradle.kts`, `Title.kt`, `Setup.kt`, `Dlc.kt`, `setup/setup.ps1`, `tools/app_icons.py`), in the shape of
Ghosts': one app with two libraries, **`libbo2.so`** (the campaign) and **`libbo2mp.so`** (the multiplayer and the Zombies,
which are one executable), the second built beside the first by `MW2_BOTH_TITLES` (`cmake/android.cmake`), the runtime alone
(`MW2_SPLIT=runtime`): the recompiled code is the player's own game package, `com.bo2.recomp.game`.

- **The launcher offers the three itself.** Campaign starts the campaign's library; Multiplayer the multiplayer's, with the
  launch data the runtime gives it; **Zombies starts the multiplayer's library with `Title.bo2ZombiesLaunchData`**, the
  1000 bytes the campaign's `startZombies` writes (header word 11, byte +860 = 1; the Windows runs above), because the
  title's own mode screen does not appear in our build. A relaunch the title itself asks for
  (`XamLoaderLaunchTitle("default_mp.xex")`) goes through the app's run request as the other titles' do.
- **In the app** the title is its own (`Title.isBo2`, title id `415608C3`, the disc's version alone, the DLC entry not
  offered because the packs need the title update, no update repository, no performance reports, the drivers' list of
  Black Ops'), and the bots' default map is `mp_raid` (`runtime/bo1_bots.cpp`; Black Ops' recipe is the one that runs).
- **The app's side is checked without the disc** against `config/abi/bo2` and `config/abi/bo2mp`: the code's extent, the
  252 and 313 system calls the executables import, and the SHA-256 of each recompiled tree (`17b00ac4...` and
  `b0e361b2...`), recorded by an Android configure with `-DMW2_SPLIT=game -DMW2_ABI_RECORD=ON`. **They must be recorded
  again whenever the recompiler, its patch or `config/BO2.toml` and `BO2MP.toml` make other code.**
- **Built** (5 Dec 2026): the app `:app:assembleBo2Tu0Debug` with the bundled Turnip (`android/fetch_deps.sh` first; 117 s, a 14.8 MB apk
  holding both Turnip zips), and the game package `-Pgame=bo2` from libraries built on the PC with the NDK's CMake in the form `setup.ps1`
  uses (`-DMW2_SPLIT=game`, Release `-O3`; `libbo2game.so` 103.6 MB in 82 s, `libbo2mpgame.so` 117.0 MB in 136 s; package 71.2 MB). Their ABI
  statements are the app's (`ec48cd72e56b`, `4e96d06af82e`; the app's log says it takes both).
- **Run on the AYN Thor** (Adreno 740, bundled Turnip 27.0.0-R2, own suffix app `.b2`, a trimmed disc image of 4.30 GB read in place):
  **verified** (a) the launcher's three entries: PLAY starts `libbo2.so` + `libbo2game.so`, MULTIPLAYER and ZOMBIES `libbo2mp.so` +
  `libbo2mpgame.so`, the Zombies entry with the launch data of byte +860 = 1 (`exec default_zm_gamesettings.cfg` runs; "BLACK OPS II
  ZOMBIES" front end); driver self-test passed, renderer ready 0.47 s into the run, no `[e]` line in any run; (b) the campaign from the first
  run's screens (welcome, brightness, audio, safe area) to `devmap angola`: the level loads in 36 s, the opening scene plays, play with the
  title card, checkpoints and a death with its reload: 358 s of play at 96.1 frames a second (60 s of walking and fighting: 104.5 at 7.3 ms
  of chip a frame, the title's 1024x600 scene drawn at 58% of its width in 80% of the frames), memory 429 of the 512 MB physical bank from the
  title's start; (c) a multiplayer match on `mp_raid` with six bots (`MW2_BOTS=6`): 24.6 s to the class screen, then 187 s of play at 103.2
  frames a second, chip 5.6 ms, the scene at full width in 60% of the frames; (d) Zombies from the launcher's entry: TranZit loads in 22 s,
  64 s of play at 104.0 frames a second, chip 7.3 ms (the same dark depot as on Windows);
  (e) touch: Fire answers (30 to 13 rounds in a hold), the stick answers (the overlay's knob), a finger's look reaches the runtime exactly
  (`look: turn -8.9485` for 100 px) but only as a right-stick deflection, because the BO2 blocks lack `T_AimAssist_UpdateInput` and the
  rest of the look set; (f) the 60 Hz cap (`MW2_FPS_LIMIT=60`, `MW2_FPS_AUTO=0`, `MW2_ADAPTIVE=0`, as the 120 Hz governor's own rule shrank
  the scene to 58% for 80% of the campaign's frames): 59.9 frames a second over 54 s of play, chip 8.6 ms at the full scene. The launcher
  said MODERN WARFARE 2 until the flavour had English strings of its own (232aa5ad).
- **Not done in the first Android build**: `setup/setup.ps1 -Game bo2` (about thirteen edits, each in an unnamed private region with `@public ghosts:` / `@public:` stand-ins; installed by
  hand), a branch for `launcher/report.cpp` (reports would go to the default repository), the issue form's game option and the flavour's 13 translations.
  (The note that stood here, that the on-device kit lacks `tools/ctr_branch_extents.py` so that the game package has to be built on the PC, is out of date: the
  kit's statement check passed for the disc's two titles and the update's two on the Thor, which built all four libraries itself: "Title update 18, run on the AYN Thor" below.)
- **The first touch-hook runs (Windows, no window)**: the look as an angle and the field of view are in both title blocks (the
  table above). Scripted turns through the phones' look path (`MW2_TOUCH_LOOK=1`, counts times 0.11 degrees times the sight's scale), the
  client's angles read back before and after: the campaign's first level 13 of 13 within 0.1 degree (400 counts from the hip 44.0139 of
  44.0000 at worst, 28.6081 of 28.6081 down a sight of 0.6502); a match with bots 12 of 13 (32.2061 of 32.2061 down a sight of 0.7320;
  the one beside: 0.27 short while walking and firing); Zombies exact for every kind of turn in one run or another, never all thirteen in
  one (turns in the map's first seconds were lost, and one run's match ended half way). With the executables built before, the same
  turns gave nothing or a stick's deflection (Zombies: 30.4 degrees for 110 asked, 35.5 for 9.9). `MW2_FOV=90` gives 106.26 degrees
  across for 80.69 and leaves the hip's turn as it was; a sight's turn follows its own angle (0.6045 and 0.6902 at 90). The title's
  frame-rate limiter holds nothing (a limit of 45 or 90 let 400 to 600 frames a second through), so the runtime holds the presents
  (`kTitleLimits` in `runtime/gpu/d3d_hooks.cpp`): 45 and 90 a second; a limit of 30 gave 60 in this run. The scene is 880x720 in a
  1280x720 frame (the video configuration at `82AC3BF8` in the multiplayer), which `runtime/render_size.h` now says, so the scene that
  follows the load finds the title's own surfaces: in Zombies the same view at 58% of the width and whole in turn has an edge measure of
  2.9 to 3.3 against 8.4 to 8.8 and the HUD as it was. Before, it looked for surfaces 1040 wide, which only a 1040x1024 depth target is.
  The function that makes the sizes is not hooked.
- **A frame limit of 60 in the Thor's 60 Hz display mode (6 December 2026, `bo2-limit-60`)**: `angola`'s opening ran at 54.3 to 56.0 frames a second with 15 to 23 gaps over 100 ms (up to 407 ms) and a six-bot match on `mp_raid` at 54.5 to 56.2 with 9 to 21, both at the player's limit of 60 (the saved preference: the display goes to its 60 Hz mode; held at 120 Hz with the limit as a switch, one run gave 59.2 with 2 gaps). The cause is a priority, not a lock (the page-fault blocks seen in a trace are threads taken off a core; the memory watch's protection changes cost 37 to 46 ms a second in the stalling and the clean runs alike): the decoder is kicked from the main thread, `Backend`, `Server` and the three `JQ Worker`s (and `Database` in the campaign), `apu/xma.cpp` raised each to nice -16 as XAudio2's own threads, and the ring consumer and the recorder, at the game thread's -8, were left ready to run and not run. `T_XMA_KICK_RAISES` is 0 for this title (`MW2_XMA_RAISE`): 60.00, 60.00, 60.00 and 59.39, 59.98, 60.02 frames a second, one gap over 100 ms in six runs, the mixer late and the audio frames dropped less often than before. The consumer and the recorder raised with the threads instead (`MW2_RING_FOLLOWS`, not kept) held the frames about as well and left the mixer behind: 766 to 814 late mixer frames in three of six runs. Measured on the Thor with three runs of each arm and per-thread samples; the table is in [audio.md](audio.md#who-the-decoders-kick-raises).

## Title update 18 (the update's executables: `bo2tu18` and `bo2mptu18`)

The package (`tu00000002_00000000`: STFS, content type 000B0000, title 415608C3, media id 05C7492A, base version 2, the update for this disc)
holds `default.xexp` (SHA-256 `690c279d...`), `default_mp.xexp` (`5d578097...`, the value bo2-360-nx asks for) and 43 data files (the `patch*.ff`
and `*_patch_loc*.ff` fastfiles, six Zombies `zm_*_patch.ff`, `patch_all.ipak`, the `.sabl`/`.sabs` sound banks). The data is for the update's
executables alone (the disc's executable dies on the first zone and on the sound bank), and the DLC packs need the update's code.

- **The executables**: XenonRecomp's patcher (`tools/xexpatch.cpp`) applies each patch to the disc's executable. Multiplayer image SHA-256
  `edc4b04b...` (47,054,848 bytes, version 0.0.18.2, entry 827DB460, `.text` 7DEB24 bytes against the disc's 6EC994); campaign `a87f13b1...`
  (38,731,776 bytes, entry 825C69B8, `.text` 60D8B4 against 5FBAEC). What moved, with branch targets and immediates blanked: 13,781 of the disc
  multiplayer's 16,949 functions of 96 bytes and more (81%, 71% of their bytes) are in the update's, which has 19,067; 13,258 of the campaign's 14,448
  (92%). The recompile counts 44,538 functions in the multiplayer (disc 39,695) and 34,731 in the campaign (34,475). The Switch port's 30,096 is its
  SDK's reachability count and does not compare.
- **Every address again, by function**: `tools/map_bo2_tu18.py` finds the disc's functions in the update's by their instructions (twins told apart by
  their neighbours), the data from the code that loads it, the kernel import records by their (library, ordinal) words and the exception handlers by
  their counts, and writes `config/BO2.tu18.toml` and `config/BO2MP.tu18.toml`. What the instructions did not find was found by what it is:
  Com_Error (the most called function that leaves by longjmp: 734 callers), the aim assist's input (172 bytes, one caller, as the disc's) and the
  field of view's CG_CalcFov (the one caller of the helper, which matched). `runtime/title.h` has the update's blocks. The aim assist's constants are the disc's (4816, 108, 204,
  the axes, the stick's rest 4804); cg's stride went from 0x85900 to 0x87700 and its sensitivity scale from + 0x681AC to + 0x682F8 (campaign + 0xB9A6C
  to + 0xB9AAC): read from the twins and **checked by the scripted turns** ("The touch hooks on the update's executables", below).
- **Recompile** (`MW2_TITLE=bo2tu18` / `bo2mptu18`, the disc's pipeline with `bo2/tu18/` and the `.tu18` configs): four kinds of instruction the disc's
  executables lack, all in the multiplayer: `vslo128` (48), `vpkuwum128` (26), `vmaxuh` (36), `vminuh` (28), added to the general set.
- **Runtime**: the update's package is the title's `update:` (mounted as Black Ops III's), the patch is applied to the disc's executable at every start
  (`kUpdateImageSha256` in `install.cpp`), a package's root can be opened as a folder (the title opens `update:\` first), and a package's licence of
  bit 0 alone (a trial: Nuketown 2025's) is told as all bits, which the title otherwise refuses as PLATFORM_MISSINGMAP.
- **Windows runs** (the disc image in place, the package and the unpacked packs in `MW2_DLC_DIR`, no window): the multiplayer menu; a bots match on
  `mp_raid` (class screen, killcam, 60 a second); TranZit through its game over and back to the lobby; the campaign's first mission and its
  cutscenes at 60 a second; **Revolution (`mp_hydro`) and Nuketown 2025 (`mp_nuketown_2020`) mount as `dlc2:` and `dlc1:` and play with bots**.
  Not tried: Uprising, Vengeance, Apocalypse, Nuketown Zombies, the licence packs.
- **Open**: the other packs' play (below); Zombies' rounds beyond the first game over; the app flow on a phone (the declarations are made and
  tested on the PC; below).

### The touch hooks on the update's executables (Windows, no window; 5 Dec 2026)

The proof of "the touch hooks as proven on Windows" (above), run on `bo2tu18` and `bo2mptu18` with the disc image in place and the owner's package in
`MW2_DLC_DIR`: the same scripted turns (`MW2_TOUCH_LOOK=1`; counts times 0.11 degrees times the sight's scale), the client's own angles read out of the
game's memory before and after each turn and set against the asked angle, **a turn passes within 0.1 degree**. The addresses the harness reads are the
update's own, read from `CL_GamepadMove` (campaign `821EE390`, multiplayer `82261308`, the one caller of each look entry), not the disc's: the client's
angles at `[82929120]` + `0x1C90` (pitch) and `0x1C94` (yaw) in the campaign, at `[82C70F4C]` + client times `0x8A3E0` (the disc's `0x8A3D0`) + `0x2C8C`
and `0x2C90` in the multiplayer; cg at `[83B2D838]` and `[82BBAE68]`, the view as drawn at cg + `0x9DA44` and cg + `0x4D8A4` (the disc's + `0x100`).
The first campaign run read the pointer wrongly (`82928F20` for `82929120`): the harness, not the game; nothing was changed in `title.h`.

| | campaign (`angola`, runs `T-cam2`, `F-cam-90`) | multiplayer (`mp_raid`, six bots; `T-mp`, `F-mp-90`) | Zombies (TranZit; `T-zm2`, `F-zm-90`) |
|---|---|---|---|
| the 13 turns, hip and sight, fast and slow, walking | **13 of 13**, worst 0.0003 degree | **13 of 13**, worst 0.0002 | **13 of 13**, worst 0.0003 |
| the view as drawn within 0.1 (not a pass condition) | 5 of 13: its pitch differs 0.14 to 1.39 after the hip's pitch turns, the fast turns and down the sight, as on the disc (7 of 13) | 13 of 13 | 13 of 13 |
| turn rate scale down a sight (disc) | **0.6502** (0.6502) | **0.7320** (0.7320) | the pistol's sight leaves 1.0000 (1.0) |
| sensitivity scale at cg + `0xB9AAC` / `0x682F8`, same moment | 0.6502 | 0.7320 | 1.0000 |
| `MW2_FOV` unset: the view across, its angle | 80.69 degrees, 65.00 | the same | the same |
| `MW2_FOV=90`: across, angle; the turns | 106.26 degrees, 90.00; 8 of 8 hip and sight turns | 106.26, 90.00; 13 of 13 | 106.26, 90.00; 13 of 13 |
| `MW2_FOV=90`, down a sight: across, angle, scale (disc) | 77.74, 62.31, **0.6045** (0.6045) | 85.25, 69.23, **0.6902** (0.6902) | none (the pistol's sight does not zoom) |

- The two offsets that moved are right: the sensitivity scale read at `0xB9AAC` and `0x682F8` is the aim assist's turn rate scale to four places in
  every sight (0.6502, 0.7320, 0.6045, 0.6902), and a sight's turn follows it to 0.0003.
- Zombies, the first run (`T-zm`, no `god` command): 9 of 13. The player was downed in the depot and the turns after were lost (400 right gave -36.5 of -44,
  400 left 0, the fast turn +85.2 of +30, walking 0 of -33), as the disc's Zombies run lost some in its first seconds (the log has stalls of 1 to 2 s
  and 0 presents at those seconds). The second run (`T-zm2`) gave the console's `god` at the first view and had all 13 in one run, which the disc's
  runs never had: the turns were the same turns, none was asked twice (`seq-look-retry.py` asks a lost Zombies turn again; it did not need to).
- Not shown: a turn with a target under the sight; the touch path on a phone (below).

**The frame limiter** (`MW2_FPS_LIMIT`; presents a second from the log's `gpu: presents per second` rows over 51 seconds of the match from 50 s and 56
seconds of the level from 235 s; the runtime's limiter `kTitleLimits` is the disc's, nothing was changed):

| limit | `mp_raid` (`L-mp-<n>`) | `angola` (`L-cam-<n>`) | the disc's (Bo2Hooks) |
|---|---|---|---|
| 30 | **58.1** (60 in 40 of 51 seconds, 5 and 40 at two stalls, never under 52 but at those): not held | **59.2** (60 in 39 of 56 seconds, 52 or more in all): not held | 60 |
| 45 | 40.9 (45 in 30 of 51 seconds, 0 to 43 at the stalls of the match's start, never above) | **45.0** (45 in 56 of 56 seconds) | 45 |
| 60 | 59.8 (56 to 60) | 59.8 (57 to 60) | 60 |
| 90 | 89.6 (85 to 91) | 89.5 (82 to 90) | 90 |

So the limiter does the same on the update's executables as on the disc's: 45, 60 and 90 held (the log says "the runtime's limiter ... a present held
until 22222 us" and 11111 us; never a second above the limit), **30 gives 60 and is still open**: the log says "the console's at half rate: a frame
retired at every second guest blank" and the guest's presents come at 60 all the same. That is the runtime's pacing, not an entry of the title blocks,
and was not worked on here. The device's present interval at +14000 is read at the same offset in the update's D3D (functions of the disc's shapes at
`82170860`, `8217A3E0` and `8264A918` in the multiplayer against the disc's `82120468`, `82127338` and `825A5720`; read from the code, not from a live
device).

### The app flow for the update (declarations and tests on the PC; run on the AYN Thor, 5 Dec 2026)

**Status (the owner's decision, 5 Dec 2026): the disc's version is the default, and title update 18 is an optional step for the map packs, never required.**
Without the package the game is the disc's version and plays as before; nothing in the app asks for the update. The update is for a player who has its package and
wants the packs (Revolution, Nuketown 2025 measured). What the player does, in five steps (times measured on an AYN Thor on the charger):

1. Set up the game as usual: SET UP THE GAME, pick your own `.iso` (the app finds it in Download, or asks for the file). The disc check takes under 4 s and the
   on-device build of the disc's two libraries 336.6 s: **about 7 minutes** to "Ready to play" (7 min 3 s measured).
2. Copy `Content\0000000000000000\415608C3` off your Xbox 360 to the phone: the title update 18 file `tu00000002_00000000` is in its `000B0000`, the map packs are in `00000002`.
3. Main screen, ADD DLC, CHOOSE A FOLDER, pick that folder, ALLOW (Android asks once to let the app into it): the app checks every file (header, every 4 KB
   block) and copies it, **3 seconds** for the 90 MB package; a damaged or cut copy is refused with a sentence that names it.
4. The app builds the updated game by itself, with no button: **360.7 s, about 6 minutes on an AYN Thor, not the 20 minutes estimated before** (executables 1.0 s,
   recompile 22.2 + 28.3 s, compile 134.6 + 174.3 s, link 0.3 s; 318 files, eight compilers, battery 29 C). Keep the charger connected; the disc's version plays meanwhile.
5. Add DLC then says the campaign, Multiplayer and Zombies start as the updated game (title update 18): play; the packs' multiplayer maps are in the game.

**Back to the disc's version:** hold the title update in Add DLC and remove it. The three entries start the disc's libraries again (checked on the Thor: the log reads
"BO2 multiplayer on Android", `libbo2mpgame.so`, "2 packages and no title update"). Saves, the multiplayer profile and the settings are kept either way (their SHA-256
were identical before and after the update build).
**Not shown** (not run on a phone): the packs' maps in the in-game map list (the maps were started by the runtime's bots recipe, `MW2_CONTENT_LEVEL`); the other packs
(Uprising, Vengeance, Apocalypse, Nuketown Zombies, the licence packs) and any Zombies map of a pack; any phone but the AYN Thor; a damaged (same size), wrong-game or
wrong-update package on a phone (only a cut copy was tapped; the other sentences are unit-tested); the hold-to-remove tap in Add DLC (for the disc-version check the
package was taken out of the dlc folder with adb).

**What a player does.** The disc image as before: the app's disc check (title `415608C3`, executables `default.xex` and `default_mp.xex`, the disc's
SHA-256 `3b679d48...` and `f6827cbb...` and version 2) and the on-device build of the disc's two libraries, `bo2` and `bo2mp`, are untouched. The update
is optional: Add DLC takes the packages off the console's `Content\0000000000000000\415608C3` (the update's package `000B0000\tu00000002_00000000`,
90,140,672 bytes here; the packs in `00000002`), each checked as every game's are (`PackageCheck`: title id, content type, the header's SHA-1, the
SHA-1 of every 4 KB block, the block count against the length). With a package of `000B0000` in the dlc folder the build looks again and makes the two
libraries the update needs.

**The declarations, one mechanism with Advanced Warfare's title update 17 and Black Ops III's 5:**

| what | where | value |
|---|---|---|
| the update's package | `UpdateNeeds` (`BLACK_OPS_II`) | title update 18, file `tu00000002_00000000`, `versionIsNumber = false`: the package says version 2 and base version 2 (the disc's), which no other update of this game differs by (as Advanced Warfare's two), so a package is never refused by its number and the patch decides; a failure names title update 18 and that file |
| the package's own checks | `PackageCheck` (generic) | the real package is whole by its header hash, its block count and every block hash (`PackageCheckTest`, with `MW2_TEST_BO2_TU18`) |
| the two executables | kit titles `bo2tu18` (`default.xex`, `BO2.tu18.toml`, tree `ppc_bo2_tu18`) and `bo2mptu18` (`default_mp.xex`, `BO2MP.tu18.toml`, `ppc_bo2_mp_tu18`), `updateFolder = bo2/tu18` | `build.gradle.kts`, `kitGames["bo2"]`: from the disc's executable kept by the disc's titles and the package's `default.xexp` / `default_mp.xexp` (`NativeBridge.nativeMakeUpdatedExecutable`), built only while a package is in the dlc folder (`GameBuild.needed`: the title is not one the app carries) |
| their SHA-256 (the image the patch makes) | `runtime/install/install.cpp` (`kUpdateImageSha256`, and `MakeUpdatedExecutable` by name) | campaign `a87f13b196f5170e48b925a9fa0ed707de488a143a625e04860e4d70ebf70813`, multiplayer `edc4b04b2eb536718af3bf6e25704527e8971be8ac5252bd4881bc146c90d609`; none in the kit, as awmp17 has none; `tests/xex_hashes_test.cmake` holds the two places of each together |
| the generated code | `config/abi/bo2tu18/`, `config/abi/bo2mptu18/` (made by `-DMW2_ABI_RECORD=ON`) | trees `ea7ef5c05ea95f24387a4c1963e77779bfe004a1d4fa8565a7a68cad0857c89f` and `e4abc0b4f1a8310de85ecf11de23e082e39f227ff702637177333074b7e1120c`; statements (what the library says of itself) `27c1eb820171` and `5ec243b39d0a`; 255 and 364 system calls (the disc's 252 and 313); recorded again whenever the recompiler, its patch or the two `.tu18` configurations make other code |
| the libraries and what starts | `LIBRARY_SP_UPDATE = bo2tu18`, `LIBRARY_MP_UPDATE = bo2mptu18` (`build.gradle.kts`), `cmake/android.cmake`, `TitleUpdate`, `Title.runLibrary` | the app carries four runtime libraries; while the package is there and both update libraries are built **both** executables start as the update's, never one of each (**inference**: the campaign and the multiplayer share one profile, and Advanced Warfare's disc executable reset its custom classes after the update's had written the profile) |

**A player without the package** sees nothing new: the three entries start the disc's executables, as measured on the Thor; the update's two libraries are
not built (`wanted` lists them only when a package is there). Add DLC, if they add packs without it, says (the flavour's own wording,
`dlc_update_missing`): "... but not the game's title update 18, which the map packs need: it is the file tu00000002_00000000 in the game's folder
000B0000 under Content\0000000000000000 on the console's hard disk. Until it is added the game is the disc's version, without the map packs: the
campaign, Multiplayer and Zombies play as before." A package of the wrong game or kind, a damaged or cut copy: the sentences of every game (`PackageCheck`). An update that
is for another pressing of the disc, or an older update, fails the patch or the image's SHA-256 and says "No title update in the dlc folder fits this
disc: Black Ops II needs title update 18 as it was made for your disc ..." (the runtime) and, on the build, `build_update_hint` (title update 18, the
file's name, "a file that was damaged or cut short fails the same way").

**Recommendation: the disc-only executables stay a supported path** (the default), the update an option for whoever has its package and wants the packs.
- *Why*: the disc's executables are the proven default on a phone (Bo2Touch, and the run below), and the update's run on a phone too now (below), but without the packs
  the update changes nothing a player asked for, and the player who has no package (the disc is all most have: the update is a file off a console that played
  the game online) is not turned away. A game that works from the disc alone is also the fallback when the update's build fails or is out of date.
- *Cost of keeping both*: four libraries to carry and build (the APK is 20.7 MB with the four runtime libraries, 3.4 MB each; the game code built on the Thor is 30.2 and
  34.6 MB for the disc's two and 30.5 and 39.2 MB for the update's, without the PC build's debug information), the on-device build roughly doubled while a package is
  there (**measured** on the Thor: 336.6 s for the disc's two libraries and 360.7 s for the update's two, about 6 minutes each way; the 20 minutes estimated here before
  from Advanced Warfare's Flip 2 figure were wrong), a test matrix twice as large, and the profile caveat above.
- *Cost of dropping the disc's*: the Thor-proven path, smaller APK and one build, but no game at all without a package that a console owner has to take off
  a drive and, for the packs, a console that held the content. Not recommended.
- *Not shown*: the packs' maps in the in-game map list; the other packs (Uprising, Vengeance, Apocalypse, Nuketown Zombies, the licence packs) and any Zombies map of a
  pack; other phones (only the AYN Thor, Android 13); a damaged, wrong-game or wrong-update package on a phone. The build kit on a device, the update's libraries loading
  and the app's screens with a package, listed here before the run, are shown on the Thor (below).
- *Measured on Windows, a package in the dlc folder and no update code*: the disc's multiplayer (`bo2mp`, the disc executable; `MW2_DLC_DIR` with the update's
  package alone; `D-mp`, 150 s) logs "COD: Black Ops II Title Update ... is a title update, whose files are for the executable it makes; this is the
  disc's" and does not give it the package; `mp_raid` with six bots loads and plays (50 to 60 presents a second, stalls at the loads), no `[e]` line. So a
  phone whose update build is still to come, or failed, plays the disc's game as before. The disc's campaign was not run with the package.

### Title update 18, run on the AYN Thor (5 Dec 2026)

The app built from `eaf43ba8` (own suffix `.b18`, bundled Turnip 27.0.0-R2, the owner's full 8.74 GB disc image in Download, the owner's package and two packs added
through Add DLC; the phone's own toolchain package 3 used as it was). Every figure was run on the phone; the 60 s windows start 6 s after the log's "in play at".

| step | result |
|---|---|
| disc only: set up to "Ready to play" | the app found the image itself; disc check under 4 s; BUILD THE GAME 336.6 s (recompile 22.2 + 25.3, compile 130.4 + 157.8, link 0.4; 298 files); 7 min 3 s from the disc tap; the statement check passed for both titles on the device |
| disc only: multiplayer with 6 bots | player-name question, class screen, in play 25.1 s, 108 frames a second |
| package added (ADD DLC, CHOOSE A FOLDER) | check and copy 3 s; the build started by itself; executables made in 1.0 s, byte-identical to the PC's (`d849dd55...`, `cb502156...`); 360.7 s in all; statements `27c1eb820171` and `5ec243b39d0a`; saves, multiplayer profile and preferences identical before and after |
| a cut copy (60,000,000 of 90,140,672 bytes) | "COD: Black Ops II Title Update is incomplete: copy it again from your console."; nothing copied, the build went on |
| update's multiplayer `mp_raid`, 6 bots | in play 25.7 s; 60 s: median 114, mean 111.2 fps, chip 6.09 ms; touch look: six drags within 0.0002 degree of the asked angle (update's client at `[82C70F4C]`, cg `[82BBAE68]`); aim zoom 0.7320 (tangents 0.8494/0.4778 to 0.6217/0.3497); fire MTAR 30 to 18 of 90 |
| update's Zombies TranZit | in play 68.4 s; 60 s: median 112, mean 108.0 fps |
| update's campaign `angola` | in play 82.2 s; 60 s: median 115, mean 111.9 fps, chip 6.73 ms |
| limits (multiplayer) | 90: median 90, mean 87.1; **60: median 58, mean 55.3, min 36: not held in a match's first minute**; 30 not run |
| Revolution `mp_hydro`, Nuketown 2025 `mp_nuketown_2020` | mounted `dlc1:` and `dlc2:` (the other way round on Windows); both load and play with bots: in play 27.1 s and 26.5 s, median 102.5 and 101 fps, `[e]` 0 |
| the disc's libraries again | package taken out of the dlc folder: "BO2 multiplayer on Android", `libbo2mpgame.so`, a bots match in play at 26.1 s |

Two app-flow faults found and fixed (`c1f6e668`, with the unit tests `GameBuildNameTest` and `ZombiesLaunchTest`): the build's progress line called the update's campaign
library "multiplayer with your title update"; and the bots count set for the multiplayer was also asked of the ZOMBIES entry (the multiplayer's program in its Zombies
mode), where the runtime queued `map mp_raid` over the Zombies' start and the run never reached a level (after the fix: in play 68.7 s, no bots line). No `[e]` line in
about twenty runs. Seen and left: the launcher still reads "Ready - campaign and multiplayer installed" and "TU0 DISC VERSION" while the update is in use (only Add DLC
says it); limit 60 is below 60 in a match's first minute (the disc's campaign opening was 55.4 on Bo2Touch); Add DLC counts packs without the update ("0 packages and the title update").

### The other packs (the owner's own, read-only; nothing unpacked for this)

The owner's eight map packs are content packages (type 2, title `415608C3`, version 0). What each holds is read
from the package's file table (a script read the first megabytes of each package and wrote nothing; the two small
ones were read the same way for this). The update's multiplayer executable has the strings `dlc0` to `dlc5`, `dlczm0`, `%s:\mtx%d.id` and `seasonpass`,
so every pack below but the Season Pass's marker is one it reads.

| pack (archive) | package size | marker | multiplayer maps | Zombies | state |
|---|---|---|---|---|---|
| Nuketown 2025 (`Nuketown 2025`) | 129 MB, 7 files | `dlc0.id` | `mp_nuketown_2020` | none | plays with bots on the update (above) |
| Revolution | 1.99 GB, 175 files | `dlc1.id` | `mp_hydro`, `mp_downhill`, `mp_mirage`, `mp_skate`; 3 factions (`snow`) | `zm_highrise` (Die Rise), `zm_transit_dr` and their `_patch` | `mp_hydro` plays with bots; the Zombies maps were not tried |
| Uprising | 1.85 GB, 133 files | `dlc2.id` | `mp_magma`, `mp_studio`, `mp_vertigo`, `mp_concert` | `zm_prison` (Mob of the Dead), `_patch` | not tried |
| Vengeance | 2.09 GB, 200 files | `dlc3.id` | `mp_bridge`, `mp_castaway`, `mp_paintball`, `mp_uplink`; 6 factions | `zm_buried`, `_patch` | not tried |
| Apocalypse | 2.13 GB, 158 files | `dlc4.id` | `mp_dig`, `mp_frostbite`, `mp_pod`, `mp_takeoff`; 3 factions | `zm_tomb` (Origins) and `zm_tomb_ee.webm`, `_patch` | not tried |
| Nuketown Zombies | 194 MB, 31 files | `dlczm0.id` | none | `zm_nuked`, `_patch` | not tried |
| Premium Content 1 | 57 KB (one 21-byte file) | `mtx0.id` | none | none | a licence only; not tried |
| Season Pass | 57 KB (one 11-byte file, `Season Pass 2012.txt`) | none of the executable's: it has no `seasonpass.id` | none | none | a licence only; not tried |

**What each would need to be tried** (the way Revolution and Nuketown 2025 were: the package unpacked from its archive into the dlc folder, a map started
from the console on the update's multiplayer, a bots match as `mp_hydro` was):
- *Uprising, Vengeance, Apocalypse*: a copy of the single member into the dlc folder (7-Zip streams it: 1.8 to 2.1 GB each, 6 GB for the three, and D: has
  less than 14 GB free, so C:); `devmap mp_magma` / `mp_bridge` / `mp_dig` on `bo2mptu18`; each one's first map and the sound banks of its maps
  (`mpl_*.all.sabl` and `.sabs` as Revolution's) are the first things that can fail. The Zombies maps of each, `zm_prison`, `zm_buried` and `zm_tomb`, are
  the Zombies mode's launch data (byte +860 = 1) and `devmap zm_prison` and so on; the disc's multiplayer mode ends in "Exceeded limit of 5200 'xanim'
  assets" for a Zombies map, so the mode must be right, and these maps are larger than TranZit (their zones: 133 to 200 files each with 10 to 16 image
  packs), so a pool limit of the executable (xanim, images) is the likely stop (**inference**).
- *Nuketown Zombies*: the one small package with `zm_nuked`; the update's Zombies mode and `devmap zm_nuked`. It is the cheapest first test of a Zombies pack.
- *All six together*: the update's executables list the packs in a table the runtime fills in the order the packages sort in (Revolution mounted as `dlc2:`
  and Nuketown 2025 as `dlc1:`: the marker, not the mount's name, says which pack it is); whether seven packs mount at once, and in what order, is not
  known (the runtime's list holds twelve for Advanced Warfare; the title's own table was not read for this).
- *Premium Content 1 and the Season Pass*: nothing to play. The runtime already tells a licence of bit 0 alone as every bit; whether the title wants more of
  them (`checkdlcownership`, `hasseasonpass`, the `mtx` probe of `%s:\mtx%d.id`) is the only question, and a player's package without a `seasonpass.id`
  looks like one the executable does not read (**inference**).
- *In the app*: nothing more than the update itself: Add DLC takes any package of the game, and the game lists what it finds.

## Open, in order

1. **More campaign**: the other levels (`afghanistan`, `pakistan`, `karma`, `la_1` and the rest) by the same console
   command, the end of a level and the next one's start, the menu's choice of save device (Resume Story does load
   checkpoints on the Thor), a frame of an enemy falling, and the weapon finder's surround and markers (unjudged, above).
2. The colour of the levels and the front end against the console's (the title's colour table is applied to every
   presented frame), and TranZit's first frames, which are very dark.
3. **More multiplayer and Zombies**: System Link with a second player, longer Zombies rounds and the bus run,
   and the other Zombies maps of the disc. The Android launcher starts all three modes; a title-requested relaunch
   on Android has not been verified. In the Windows bring-up, the campaign's `XamLoaderLaunchTitle("default_mp.xex")`
   ended the development run with "start that build yourself".
4. **The other DLC packs with the update's executables** (Uprising, Vengeance, Apocalypse, Nuketown Zombies, the licence packs: what each holds and
   needs is listed above) and the packs' maps in the in-game list; the update's app flow ran on the Thor (above). Without the update the packs do not play (`823A3FD8`, above).
5. The profile and settings pointers, and the function that makes the video sizes (880, 720 and 1280 are loaded together at
   `826CAAF0` in the campaign and `827D9790` in the multiplayer), so that the title itself can be given a smaller scene.
6. For title update 18, the touch hooks on a phone in the campaign and Zombies, and the 30 FPS limit on Android
   (it gave 60 in the Windows run above). The touch hooks are verified in the update's multiplayer and the disc's three modes on the Thor.
