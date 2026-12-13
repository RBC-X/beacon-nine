# BEACON NINE — Chapter 1: The Landing

A first-person horror chapter for Roblox. One island, one night, up to four
players, no combat. You land on a sealed North Atlantic lighthouse station,
find seven documents and three radio bursts, restore the generator, and meet
the Keeper once.

This repository is a **Rojo project**. The place is built from source every
time you build: the island geometry is created by server code from plain
parts, and the one-off props, machines and lens come in as the ten `.rbxm`
models in `assets/models/`, so there is no Studio work to keep in sync.

- Engine: Roblox Studio, Luau
- Build tool: Rojo 7.4 or newer
- Scope: Chapter 1 only (dock, boathouse, path, station lower floor)
- Ten built models are in the place (see `MAP.md` section 2.8). Eleven
  sounds and four GUI pictures are uploaded, and their ids are in the game.
  Two animations and the chapter title backdrop still need an upload: see
  `ASSETS_LATER.md`.

---

## 1. Install Rojo

Pick one method. You need `rojo` on your PATH, version 7.4 or newer.

**A. Rojo release zip (works everywhere, no toolchain)**

1. Open <https://github.com/rojo-rbx/rojo/releases>.
2. Download the asset for your system, for example
   `rojo-7.4.4-windows-x86_64.zip`, `rojo-7.4.4-macos-aarch64.zip` or
   `rojo-7.4.4-linux-x86_64.zip`.
3. Unzip it somewhere permanent, for example `C:\tools\rojo` or `~/tools/rojo`.
4. Add that folder to your PATH.
5. Open a new terminal and check:

```bash
rojo --version
# Rojo 7.4.4
```

**B. Aftman or Rokit (pins the version for the whole team)**

```bash
aftman init
aftman add rojo-rbx/rojo@7.4.4
aftman install
rojo --version
```

Replace `aftman` with `rokit` if you use Rokit.

**C. From source (needs Rust)**

```bash
cargo install rojo --version 7.4.4
rojo --version
```

**Studio plugin (only needed for live sync, not for building)**

```bash
rojo plugin install
```

That installs the Rojo plugin into your local Roblox Studio plugins folder.
Alternatively install "Rojo" from the Creator Store inside Studio.

---

## 2. Build the place

From the folder that contains `default.project.json`:

```bash
rojo build default.project.json -o BeaconNine.rbxlx
```

You should see:

```
Building project 'BeaconNine'
Built project to BeaconNine.rbxlx
```

Double-click `BeaconNine.rbxlx`, or open Studio and use
**File → Open from File**.

A prebuilt `BeaconNine.rbxlx` is included in this folder so you can open the
chapter immediately. It is generated: rebuild it after any code change.

### Live sync (optional, easier while editing)

```bash
rojo serve default.project.json
```

Then in Studio: **Plugins → Rojo → Connect**. Saved file changes now appear in
Studio without a rebuild.

---

## 3. Studio settings: already set by the build

The build sets **Lighting → Technology** to **Future** for you, from
`default.project.json`:

```json
"Lighting": {
  "$className": "Lighting",
  "$properties": {
    "Technology": "Future"
  }
},
```

So Studio does not show the "Lighting Technology Migration" dialog, and Play
starts with no manual step. To prove it, open `BeaconNine.rbxlx` in a text
editor and look for this line inside the Lighting item:

```xml
<token name="Technology">4</token>
```

`4` is `Enum.Technology.Future`. This is true for every build, and after a
`rojo serve` sync. Do not set it by hand.

The code sets night, fog, atmosphere and the cold colour grade on the server
at start. Nothing else is required. Do not add a Sky; the default night sky
with fog is what the chapter is tuned for.

The night is tuned to be readable, not black. The key numbers are in
`src/server/LightingSetup.luau`: ClockTime 22.5, Brightness 2.3, Ambient
80, 88, 104, OutdoorAmbient 104, 116, 134, ExposureCompensation 0.3, fog
from 40 to 330 studs, an Atmosphere with Density 0.2 and Haze 0.8, a cold
grade at Brightness 0.07, and a cool moonlight spot from y = 150. Warm lamps
cover the dock, the crane apron, the boathouse, the split in the path, the
ledge, the machine room and the radio room, so every interactable can be read
without the torch. The torch itself is a spot light on a small invisible lens
part in front of the face, so the head cannot block it: Range 90, Angle 70,
Brightness 5 (numbers in `Config.Flashlight`). `MAP.md` lists every light and
every prop position.

The torch cell holds 900 seconds of light. It charges by one unit every 6
seconds while the torch is off and never while it is on. A thin bar under the
stamina bar shows the charge, and the beam blinks once when the charge falls
below 15 percent.

---

## 4. Controls

| Key | Action |
| --- | --- |
| W A S D | Walk. Slow and heavy on purpose. |
| Shift | Sprint. Uses stamina, and stamina is a real limit. |
| C or Left Ctrl | Crouch. Lowers the camera and your noise. |
| F | Flashlight on / off. The cell runs down only while on, and charges while off. The thin bar under the stamina bar shows the charge. |
| E | Use, read, crank, pump, hide. Hold E where a prompt needs it. |
| J or Tab | Journal (shared with the whole group). J, Tab, Escape, the X button or a click anywhere closes it. The cursor is free while it is open. |

---

## 5. Solo test (Chapter 1, one player)

1. Press **Play** (F5). You spawn on the dock, facing the island. The boat is
   behind you and it never leaves.
2. Look at the crane post on your right: **Dispatch** (document 1). Press E.
   The journal opens with the text. Close it with a click anywhere, or J.
3. Walk north to the boathouse. Use the tape machine on the bench:
   this is radio burst 1, and it needs no power.
4. Use the hand pump. Hold E six times. The bilge drops, and the toolbox
   prompt turns on. Read the **Handover** note on the pump housing (document 2).
5. Open the toolbox for the **spare main fuse**.
6. Leave the boathouse. Follow the gravel to the split. Read the
   **Footbridge Condemned** notice on the winch post (document 3).
7. Take the west ledge: turn left at the sign, walk the narrow rock with the
   rail on your left, hold E on the fallen beam to drag it aside. Cross the
   last of the ledge and walk to the station's front door.
8. Inside the hall, the objective changes to "Restore the generator".
   Read the **Steward's Note** on the long table (document 4). Look at the
   nine plates, and the chair facing the window.
9. Machine room (rear left door). Read the **Machinery Card** (document 5).
   Press E on the breaker panel: the main fuse is missing.
10. Press E on the fuse socket to fit the fuse. Then the fuel valve, then
    hold E on the crank for four seconds.
11. The engine catches about 1.5 seconds later. Hall lights come on, the radio
    set gets power, and the checkpoint moves to the hall.
12. **Five seconds later the encounter starts.** The hall lights die and the
    foghorn sounds. Do this:
    - Press E on the **hall lantern** to turn it off.
    - Press **F** to kill your flashlight.
    - Run to the **locker** at the east end of the hall and press E, or crouch
      (C) behind the tall counter on the east side, out of the Keeper's sight.
    - Do not sprint. Do not turn a light on.
13. After about 11 quiet seconds the Keeper stops, copies a line of crew voice,
    and walks back through the machine room door. The hall lights return.
14. Radio room (rear right door). Read the **Torn Log Page** and the
    **Physician's Note** (documents 6 and 7).
15. Press E on the radio switch: burst 2 plays. Turn the dial (hold E) until
    the readout says **91.5**: burst 3 plays, and Chapter 1 completes.
16. Open the journal (J). You should see **DOCUMENTS 7/7  BURSTS 3/3**.

This solo run takes about 12 to 18 minutes at a walking pace.

---

## 6. Two-player test

Two players are needed to prove the footbridge route and the shared journal.

1. In Studio, open the **Test** tab.
2. Set **Clients and Servers** to **2 players**.
3. Press **Start**. Two Studio windows open, both on the dock.
4. Player A reads the dispatch note. Player B opens the journal (J) and should
   already see document 1, without touching it.
5. Go to the winch. **Player A holds E on the winch again and again** (each turn
   lifts the span, and it slips back when nobody turns). **Player B walks across
   the bridge while A keeps turning.**
6. On the far bank, Player B presses E on the **bridge pin** to drop it. The pin
   latches the span up, and A can cross on foot.
7. Split up in the station: A does the generator chain, B reads the two radio
   room documents. Both journals fill.
8. Start the generator together. During the encounter, check that a player in
   the locker and a player crouched behind the counter are both ignored, and
   that a player who sprints in with the torch on is caught and wakes at the
   hall door.
9. Tune the radio. Both players see burst 3 and the "Chapter 1 complete." toast.

If a player joins after the generator is running, they spawn at the hall
checkpoint, not the dock. That is intended: progress belongs to the group.

---

## 7. What to expect (and what is silent)

- **Some sounds are still silent.** Seventeen slots play an uploaded id: the
  wind and sea beds, the foghorn, the generator hum, radio static, the voice
  burst, footsteps on timber and rock, the station door, the metal hatch and
  the lamp switch. The other twenty-nine slots have no recording yet and keep
  `SoundId = ""`, so they play silence. Subtitles still play, so radio bursts
  and machine voices are readable.
- **Fog is the map edge.** Do not walk into it expecting a wall; the island is
  a small set of parts and the fog hides the end of them.
- **The Keeper cannot be killed or damaged.** It has no Humanoid and no health.
- **The crew quarters door and the lantern stair are sealed.** They are the
  hooks for Chapters 2 and 3.

---

## 8. Sound and picture ids

The eleven sounds are uploaded. Their ids are in `src/shared/SoundConfig.luau`,
written on the slot that plays the file named in `SoundConfig.Files`:

| File | Slots that play it |
| --- | --- |
| `ocean_against_rock` | `AmbientSea` |
| `wind_open_rock` | `AmbientWind` |
| `distant_foghorn` | `Foghorn` |
| `generator_hum_loop` | `GeneratorHum` |
| `radio_static_loop` | `RadioStatic` |
| `radio_voice_burst` | `VoiceBurst1Mette`, `VoiceBurst1Copy`, `VoiceBurst2Ivar`, `VoiceBurst3Copy` |
| `footsteps_timber_wet` | `FootstepWetWood1`, `FootstepWetWood2`, `FootstepWetWood3` |
| `footsteps_rock_wet` | `FootstepGravel1`, `FootstepGravel2` |
| `door_creak_heavy` | `DoorMetal` |
| `metal_hatch` | `MetalHatch` |
| `lamp_switch_click` | `HallLanternSwitch` |

A slot with no file has no id either, and plays silence. To add one, upload
the `.ogg` and paste its id into that slot's `SoundId`. Volume, loop and
roll-off stay as they are. `MetalHatch` is wired but no Chapter 1 script
calls it yet.

The pictures are in `src/shared/Pictures.luau`, and the journal shows three of
them: the page for a document, the faceplate for a radio burst, and the cover
as the panel backdrop. The crew photograph is blocked: Roblox refused it as a
photo of people and put a moderation notice on the account. It has no id, so
the Hall Steward's Note shows no picture and its text takes the full height of
the panel. `TitleBackdrop` is still empty because Roblox refused that file too.

The two Keeper animations use the same rule: `assets/anims/*.rbxmx` are
built, `src/shared/AnimConfig.luau` names them, and `AnimationId` stays empty
until they are uploaded. The Keeper has no Humanoid, so it also needs an
Animator before either clip can play.

---

## 9. Tuning

All numbers are in `src/shared/Config.luau`, in one place:

- speeds, stamina, jump
- flashlight battery, range, angle
- noise values the Keeper listens to
- Keeper sight, hearing, speeds, patience
- pump strokes, winch decay, generator crank, radio frequency
- checkpoints

Change a number, rebuild, test. Do not tune from memory: the Keeper numbers
are balanced so a careful player always survives and a careless one does not.

---

## 10. Project layout

```
default.project.json         Rojo mapping
MAP.md                       chapter layout, prop table and layout review
assets/models/               ten built .rbxm models, placed in the world
assets/audio/                eleven built .ogg sounds, all uploaded
assets/anims/                two Keeper keyframe sequences, waiting for upload
assets/gui/                  five 1-2 MB pictures; four uploaded, one refused
src/shared/                  Config, SoundConfig, AnimConfig, Documents,
                             RadioBursts, Pictures, Net
src/server/                  Bootstrap, LightingSetup, GameState, SoundServer
src/server/World/            geometry: Dock, Boathouse, Path, Station, Keeper
src/server/Services/         Journal, Machines, Generator, Radio, Player,
                             Interaction, Keeper
src/client/                  Main, Hud, JournalUI, SoundController, Movement
GAME_DESIGN.md               chapter beat sheet and the Keeper encounter script
ASSETS_LATER.md              which audio and art assets to make for Chapters 1-2
```

The server owns anything shared: puzzle state, the journal, chapter progress
and the Keeper. The client owns input, the camera, the HUD and audio playback.

---

## 11. Troubleshooting

**No prompts appear.** Rebuild; the world is created by
`src/server/Bootstrap.server.luau`. If the Output window shows
`[BEACON NINE] Chapter 1 started.`, the world exists. Prompts are parts with a
ProximityPrompt, so check you are within 9 studs and roughly facing the part.

**The generator will not crank.** The order is: inspect the panel, fit the
fuse, open the fuel valve, then crank. The crank prompt turns on only after the
valve. The Output window prints the stage at each step.

**The Keeper never appears.** It starts 5 seconds after the generator catches.
If you walked out of the hall, it still comes in and waits for you near the
machine room door. The Output window prints when the encounter ends.

**"Building project" fails.** You are not in the folder with
`default.project.json`, or your Rojo is older than 7.0.

**Studio says the place is an older format.** Build with the command above
instead of using an old saved file; `BeaconNine.rbxlx` is generated.

**Studio asks to save the place when you close it.** Nothing in this
repository writes to the place at load time. The dirty state comes from the
`FreebuffPlayTest` plugin in `%LOCALAPPDATA%\Roblox\Plugins`. When a place
opens, that plugin sets
`Workspace:SetAttribute("PlayTestTrigger", ...)`, and Studio counts that as
an edit. The plugin is a local tool, not part of this repository, so the
repository does not change it. Close the place without saving, or remove that
plugin from the folder, to stop the prompt.

---

## 12. Third play test pass

Fixes from the third play test on `b82abbb`. Nothing here is checked by eye:
the geometry, the light and the animations are code and numbers, not a play
test.

**The boathouse door.** The house had one door, in its east wall. From the deck
the walk north runs alongside that wall instead of at it, so a player holding
W ends up beside the opening and never in it. There is now a 13.5 stud boat
door in the south wall, straight on the walk line from the deck, and the east
door is 14 studs wide (z 36.5 .. 50.5). Both are 7.4 studs high over the floor
with flush thresholds: no sill, no lip, no jamb inside either opening. Two low
kerbs on the deck and two on the beach, 0.28 studs proud, step a character
over without slowing, and funnel the walk into the south door.

**Locked wording.** No prompt names a chapter any more. The crew quarters door
and the lantern stair door both answer with `Locked.` and nothing else: no
chapter number, no hint, no story. The only line that says the chapter is over
is the end-of-chapter one, and it stays.

**The edges of the island.** `World/Boundary.luau` closes the coast with
invisible blockers that stand outside the walkable ground, with open sea, fog
or bare rock behind them, so there is nothing to see through. Where the boat
shows behind the deck end, the gap is closed with a real rail, posts and a
chain instead.

**The fall net.** `Services/SafetyService.luau` saves a player's last safe
ground once a second while they are standing on a part that carries the
`Surface` attribute. Below y = -8 the server fades them out, puts the same
character back on that ground and fades them in: no death, no respawn, nothing
lost, and it runs per player, so co-op works.

**Doors that move.** `World/Doors.luau` owns every hinge and slide, on the
server, with a sound at the start of an opening and at the latch of a closing.
Crew door 0.6 s, and it only shivers because it is locked. Boathouse door
0.8 s. Locker 0.7 s. Bilge hatch 0.6 s. Fence gate slides 0.7 s. The footbridge
falls from a raised span in 2.5 s with a shake at the start and a clunk at the
end. A moving door never collides, so it cannot carry or crush a player, and a
door refuses to close on a player standing under it.

**The light.** The outside measured 46.5 of 255 with the torch off and 54.6
with it on, against a target of 35. Brightness 2.3 to 1.85, exposure 0.3 to
0.1, ambient 80/88/104 to 62/70/84, outdoor ambient 104/116/134 to 82/92/108,
diffuse 0.72 to 0.6, atmosphere density 0.2 to 0.24 and haze 0.8 to 0.72, grade
lift 0.07 to 0.03, moon 2.8 to 1.9. Every indoor lamp is untouched.

**The prop budget.** The ten models went from 1,744 parts to 900. See MAP.md
2.9 for the table.

**The test hook.** Studio only. In the command bar:

```
local T = require(game.ServerScriptService.Server.Services.StudioTools)
T.list()
T.goto("Player1", "pump")
T.goto("Player1", "boathouse door")
game.ReplicatedStorage.State:SetAttribute("DebugPosition", true)
```

Points: dock, boathouse door, pump, gully, station door, machine room, radio
room. Each call prints the new position and the current stage. With
`DebugPosition` true it prints every player's position and the stage every two
seconds. In a live game the module returns at once and does nothing.
