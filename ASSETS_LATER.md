# ASSETS LATER — Chapters 1 and 2

**Update, asset pass:** the first set is built and in `assets/`:

- 10 models (`assets/models/`) — in the place already, listed in `MAP.md` 2.8.
- 11 sounds (`assets/audio/`) — uploaded. The ids are in `SoundConfig.luau`,
  on the slot that plays each file. Slots with no file still play silence.
- 2 Keeper animations (`assets/anims/`) — named in `AnimConfig.luau`, ids
  empty, and the Keeper still has no Humanoid to play them on.
- 5 GUI pictures (`assets/gui/`) — four are uploaded, and the ids are in
  `Pictures.luau`. The journal shows them. The chapter title backdrop was
  refused; its slot is empty and marked, waiting for one id.

Every model is built from plain parts, so the look is simple. The rest of this
file is the original list of what still needs making or licencing.

The real audio and the real voices are still missing: no file in `assets/audio/`
is a recorded performance. `radio_voice_burst.ogg` is one synthesised stand-in
used by all four voice slots.

Nothing has been uploaded or published.

This file lists the assets to make or licence later, in the order that gives
the most fear for the least work. Each entry has a slot name that already
exists in code, so adding an asset is a one-line change.

---

## 1. Audio first (sound carries this game)

Rules for everything below:

- 48 kHz, mono unless marked stereo, normalised to about -18 LUFS.
- No reverb baked in, except where noted. The game adds room sound itself.
- Loop beds must be seamless and 20 to 60 seconds long.
- Radio voices are band-passed 300 Hz to 3 kHz and lightly distorted. Never
  clean. If a line sounds like a podcast, it is wrong.

### Ambient and weather (Chapter 1)

| Slot | What it is | Why it is needed |
| --- | --- | --- |
| `AmbientWind` | constant North Atlantic wind bed, 40 s loop, stereo | the chapter has no music; this is the floor everything sits on |
| `AmbientSea` | low waves on cold rock, 30 s loop | tells the player the water is close even when they cannot see it |
| `Foghorn` | one distant two-tone horn, 4 to 6 s, with a long tail | it is the chapter's clock and the cue that the Keeper moved |
| `StationHum` | mains hum with a slow beat, 20 s loop | marks "inside, and the power is on" as a place, not a state |

### Footsteps (four surfaces, Chapters 1 and 2)

| Slot | Surface | Why |
| --- | --- | --- |
| `FootstepWetWood1-3` | dock, boathouse, hall floor | the first sound the player makes; three variants stop it sounding looped |
| `FootstepGravel1-2` | path, ledge, apron | the solo route must sound different from the co-op route |
| `FootstepMetal1-2` | machine room grate, bridge | tells the player they are on machinery, which raises tension |
| `FootstepWater1` | boathouse bilge, gully | water is the only place the player is slow and loud at once |

### Machines (Chapter 1 puzzle chain)

| Slot | What it is | Why |
| --- | --- | --- |
| `PumpStroke` | hand pump, wet leather washer, metal clack | one stroke must sound like effort, so six strokes feels like work |
| `WaterDrain` | water falling into a sump, 5 s | the reward sound for the pump |
| `WinchCrank` | ratchet drum, one turn | the co-op bridge is a rhythm; players must hear the slip coming |
| `WinchSlip` | drum spinning back, short | the failure state of the two-player route |
| `BridgeLatch` | heavy pin into a socket | the "the group is through" sound |
| `BeamDrag` | wet timber over rock, 3 s | the loudest thing in the chapter before the generator |
| `FuseInstall` | ceramic into brass clips | confirms a puzzle step without UI |
| `ValveTurn` | wheel then fuel running in a pipe | same |
| `GeneratorCrank` | hand crank, compression strokes, 4 s | must match the 4 second hold in Config |
| `GeneratorCatch` | diesel catching and settling, 6 s | the loudest single event of Chapter 1 |
| `GeneratorHum` | diesel idle, 30 s loop | stays in the machine room; tells you power is on from the hall |
| `RelayClick` | relay bank closing | power arriving in a room you are not in |
| `LightsFlicker` | filament buzz and a clunk | the encounter start cue |
| `HallLanternSwitch` | brass switch, close | the escape action must be audible to the other players |
| `LockerDoor` | thin steel door on a hinge | hiding is a noise, and that is the point |
| `RadioSwitch`, `RadioTune`, `RadioStatic`, `TapePlayer` | set warming, dial detents, carrier hiss (loop), tape motor | the radio room is the Chapter 1 payoff room |

### Voices (Chapter 1, radio filtered)

| Slot | Who | Why |
| --- | --- | --- |
| `VoiceBurst1Mette` | Mette, calm, professional | sets the baseline so the copy is recognisably wrong |
| `VoiceBurst1Copy` | Mette, same words, late and flat | the first proof that something is copying |
| `VoiceBurst2Ivar` | Ivar, tired, giving orders | the crew knew, and stayed |
| `VoiceBurst3Copy` | the Keeper using three crew voices | the Chapter 1 closer |

Cast note: one actor can do all four if the copy is processed differently. The
copy must not sound like a monster; it must sound like the person, tired.

### The Keeper

| Slot | What it is | Why |
| --- | --- | --- |
| `KeeperStep` | one wet, heavy step | the player must hear it before they see it |
| `KeeperBreath` | slow inhale, close, 3 s | dread without a jump scare |
| `KeeperNotice` | sharp intake | the exact moment it decides |
| `KeeperCatch` | impact and cut to silence | the white-out is silent after this |
| `KeeperLeave` | receding steps into wind | relief, and the promise it can come back |
| `Heartbeat` | player heartbeat, 90 bpm, loop | optional; only during `Hunt` |

---

## 2. Chapter 2 audio additions

| Slot (new) | What it is | Why |
| --- | --- | --- |
| `QuartersDoorOpen` | screws shearing, door swinging in | the Chapter 2 opening beat |
| `QuartersRoomTone` | dead air, dripping, a clock that should not run | the crew's rooms are worse quiet than loud |
| `LogPageTurn` | dry leather and paper | the log is the object of the chapter |
| `MorseKey` | brass key, one dot | the two-person radio task |
| `ReceiverDial` | coarse tuning capacitor | the second half of that task |
| `TransmitClick` | relay and carrier open | the moment the player answers |
| `KeeperAnswer` | the Keeper on the same carrier, one word | Chapter 2 cliff |

---

## 3. Images and decals

Chapter 1 shows three uploaded pictures through `Pictures.luau`. Signs, the
radio readout and document text stay SurfaceGui text, which is not an uploaded
asset. The fourth picture, the crew photograph, is blocked: Roblox refused it
as a photo of people and put a moderation notice on the owner's account. Its
entry stays in `Pictures.luau` with no id, marked `Blocked = true`.

If more images are allowed, these are the ones worth making:

1. **Station log cover** — leather, salt-stained, a hand-written "9" on the
   spine. Needed the moment the log is a physical object (Chapter 2).
2. **Child's drawing** — a crayon lighthouse with too many windows. The
   direction file names it; it is the cheapest, most human artefact in the game.
3. **Torn chart** — the island and one other shape in the fog, 1:25000.
4. **Nine plates photograph** — do not make this. It was uploaded and Roblox
   refused it as a photo of people. Build the table with plates instead, which
   the hall already does.
5. **Boathouse tide chart** — a paper strip with dates and heights, for the
   pump wall.
6. **Shift roster** — six names and one blank line.

Do not make gore, creature reference sheets, or neon signage. The style is
1981 oilskin and wool.

---

## 4. Models (not needed for Chapter 1 or 2)

The direction file says parts only. If that changes later, order of value:

1. A proper boat hull (the current one is six parts).
2. The lantern room mechanism, for Chapter 3.
3. A single believable chair, reused everywhere, instead of the box chairs.
4. Hand-held lantern with a swinging light for the player.

---

## 5. What was deliberately not done

- No asset generation tool was called.
- No SoundId was invented. Every slot stays empty until a real asset id exists.
- Nothing was uploaded or published to Roblox.
- The four uploaded pictures are referenced from `Pictures.luau`.
