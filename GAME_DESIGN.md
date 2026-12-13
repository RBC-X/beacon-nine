# BEACON NINE — Chapter 1: The Landing
## Beat sheet and state contract

This file is the source of truth for the order of events in Chapter 1. Write
Chapter 2 against it. Every beat has a trigger, a consequence, and the shared
state key it changes.

---

## 1. The chapter in one line

Players land by night, learn the crew vanished mid-shift, restore the
generator, survive one visit from the Keeper, and hear the Keeper answer on
91.5 MHz.

**Question the chapter opens with:** where is the station log, and what did the
crew hear?

**Question it closes with:** the voice on 91.5 knows how many of you are in the
hall. Who is counting?

---

## 2. Cast (voice only in Chapter 1)

| Name | Job | Role in the story |
| --- | --- | --- |
| Ivar Thrane | Station chief | Ordered the light out. Will not say how he knows. |
| Mette Vollan | Radio operator | Her voice is the first one copied. |
| Anders "Ry" Ry | Engineer | Wrote the generator card and the boathouse handover. |
| Pell Osk | Cook | Set nine plates for six people. |
| Dr. Una Fisk | Visiting physician | Wrote the "foghorn at different times" note. |
| The sixth | Unnamed observer | Missing from every document. Deliberate. |

Chapter 2 should name the sixth. Chapter 1 must not.

---

## 3. Space and route

```
                 STATION (y=4)
   machine room | hall | radio room
        |            |        |
        +---- rear wall -------+
                     |
        front door (x 4..10, z=-8)
                     |
        apron / gully crossing (z 0..28)
        |  winch + footbridge  (x 2..10)   <- two players
        |  west ledge + beam   (x=-33)     <- solo
        |
   gravel split (z 28..38)
        |
   BOATHOUSE (x -30..-2)      DOCK (z 67..93)
        |                         |
        +------ beach ------------+   spawn (0, 8, 88), boat at z=104
```

- Sea is a part at y=0. Island rock tops out at y=4. The gully floor is at
  y=1.8 with shallow water, so falling in is never a soft lock.
- The fog ends at 135 studs. There is no visible map edge.

---

## 4. Beat sheet

Beats are in the exact order a first-time group will meet them. Optional
documents are marked; the chapter still completes without them, but the journal
counter is designed to reach 7/7.

### B0 — Landing (cold open)

- **Trigger:** player spawns on `LandingSpawn`.
- **What happens:** first person, no cutscene, no UI beyond the objective line
  and the control hints. The boat is behind the player, lit, tied off.
- **Objective text:** "Find the station log. Start with the boathouse."
- **State:** `Stage = 1`. `DocsCollected = ""`, `BurstsHeard = ""`.
- **Sound slots:** AmbientWind, AmbientSea, Foghorn on a 40-70 s clock.
- **Note:** there is no "press to start". The chapter is running.

### B1 — Document 1: Salvage Dispatch (dock)

- **Trigger:** press E on the notice nailed to the crane post.
- **Consequence:** journal entry, `DocsCollected` gains `doc_landing_notice`,
  the journal panel opens on the text.
- **Why it matters:** it names the station log, the two routes, the warning to
  keep the torch off at the foghorn, and the order not to answer the radio.

### B2 — The boathouse, burst 1 (tape)

- **Trigger:** press E on the tape machine on the bench.
- **Consequence:** burst 1 plays as subtitles (Mette's voice check, then the
  same line repeated late). `BurstsHeard` gains `burst_tape_boathouse`.
- **Why it matters:** this is the first evidence that something copies voices.
  It works with no station power, so no puzzle can gate it.
- **Sound slots:** TapePlayer, VoiceBurst1Mette, VoiceBurst1Copy.

### B3 — Document 2 and the pump

- **Trigger:** hold E on the hand pump.
- **Rule:** six strokes (`Config.Pump.Strokes`), one second of hold each. Each
  stroke lowers the bilge by 0.45 and is loud (`PumpStroke`).
- **Solo note:** this task is solo by design. It is the noise baseline for the
  rest of the chapter: nothing else the player does before the station is
  louder.
- **Consequence at stroke 6:** water reaches minimum, `WaterDrained = true`,
  the toolbox prompt turns on, `WaterDrain` plays, `Stage = 2`.
- **Document 2:** the Handover note on the pump housing. Optional, but it tells
  the player where the fuse is and that the pump must not stop at four strokes.

### B4 — The spare fuse

- **Trigger:** press E on the toolbox, which is under the waterline until B3.
- **Consequence:** `FuseFound = true`, toolbox prompt off, machine room fuse
  socket prompt on. Toast: "A spare main fuse."

### B5 — The split and the two routes

- **Trigger:** walking north from the boathouse.
- **What happens:** the gravel narrows at a sign: `STATION / BRIDGE -> /
  LEDGE WEST`. Document 3 (Footbridge Condemned) is on the winch post.
- **Route A, footbridge (two players):**
  - `Winch` prompt, hold 0.4 s per turn. Each turn adds 0.3 lift. Lift decays
    0.45 per second whenever nobody turns. The span only carries weight above
    0.85 (`Config.Winch.CrossableLift`).
  - One player turns; one crosses. A solo player cannot hold the drum and be on
    the span at the same time: the span drops under them. This is intentional,
    and the notice on the post says so.
  - On the far bank, the `Bridge Pin` prompt latches the span up permanently
    (`BridgeLatched = true`). After that the group can cross freely.
- **Route B, west ledge (solo):**
  - Narrow rock shelf, rail on the sea side only. Mid-span, a fallen beam blocks
    the path. Hold E for 2.5 s to drag it clear (`BeamDrag`, very loud).
  - Longer, slower, no second player needed. This is the guaranteed solo route.
- **State:** neither route changes `Stage`. Entering the hall does.

### B6 — Into the hall

- **Trigger:** the player's own body is inside the station rooms
  (x -5..33, y 4.5..13, z -47..-9), set one stud inside the walls, and stays
  there for two one-second checks. The dock, the forecourt in front of the door
  and the roof are outside that box, so a player on the dock cannot reach this
  stage.
- **Consequence:** `Stage = 3`, checkpoint moves to the hall door, toast
  "You are inside the station."
- **What the room shows before any text:** nine plates on a six-person table,
  one chair turned to face the boarded south window, a coat still hanging wet,
  a lantern that is not on the generator circuit.

### B7 — Document 4: Steward's Note (hall table)

- Optional. Explains the nine plates and the warm lantern. First hint that the
  hall lantern matters.

### B8 — Machine room: inspect

- **Trigger:** E on the breaker panel.
- **Consequence:** subtitle "Main fuse socket is empty. Ceramic, thirty amp."
  If the player already has the fuse, the socket prompt turns on.
- **Document 5:** the Machinery Card, clipped inside the panel. It gives the
  full start order, which is the puzzle the player is about to do.

### B9 — Fit the fuse

- **Trigger:** E on the fuse socket (needs `FuseFound`).
- **Consequence:** `FuseInstalled = true`, valve prompt on, `FuseInstall` sound.

### B10 — Open the fuel valve

- **Trigger:** hold E on the valve (needs `FuseInstalled`).
- **Consequence:** `FuelPrimed = true`, crank prompt on, `ValveTurn` sound.

### B11 — Crank the generator

- **Trigger:** hold E on the crank for 4 s (needs `FuelPrimed`).
- **Consequence after 1.5 s:** engine catches.
  - `GeneratorRunning = true`
  - hall lights, machine room light and radio room light on
  - radio power prompt on
  - checkpoint moves to the hall (again, now permanent for the chapter)
  - `Stage = 4`
  - `GeneratorCatch`, `GeneratorHum` (looping), `RelayClick`
- **Then:** `KeeperService.begin()` starts a 5 s fuse
  (`Config.Encounter.Delay`).
- **Why the radio is on the same circuit:** the Machinery Card says the chief
  wanted it so. It is also why the radio is the reward for the generator.

### B12 — The encounter, part 1: the lights die

- **Time:** 5 s after the engine catches.
- **What happens:** hall power off, `LightsFlicker`, one foghorn, all clients
  get `EncounterState = "Rise"`.
- **2.5 s later:** the Keeper spawns at the machine room door, state `Hunt`,
  `KeeperNotice`, toast "Something came in through the machine room."
- **The hall lantern is still on.** It is the brightest thing in the room and
  the Keeper is drawn to it. The player has to choose to put it out.

### B13 — The encounter, part 2: escape

The Keeper reads exactly three things. Nothing else in the chapter can kill a
player.

| Input | Value | Effect |
| --- | --- | --- |
| Lit flashlight with line of sight to it | `LightOn = true` and raycast clear | score 3, it comes straight at you |
| Standing within 14 studs of the lit hall lantern | lantern on | score 3, same |
| Within 7 studs of it | `NearSense` | score 2, it feels you in the dark |
| Sprinting while it is within 42 studs | noise 16 > threshold 10 | score 1, it turns toward the sound |
| Walking | noise 6 | below the threshold: safe unless it sees your light |
| Crouching | noise 2 | effectively silent |
| Inside the locker | `Hidden = true` | invisible to it, whatever the light |

While the lantern is lit and nobody is visible, the Keeper drifts toward it
and waits under it. Cutting the lantern is therefore not cosmetic: it takes
away the place the Keeper wants to stand.

**Escape rules (all three work):**

1. Turn the lantern off (E) and the flashlight off (F), then break line of
   sight: crouch behind the tall hall counter.
2. Get in the locker (E) and stay still.
3. Cut all light and stand still out of its way. It walks to where you were,
   finds nothing, and loses interest.

**Catch:** within 4.5 studs while it knows where you are. Screen goes white
(`KeeperCatch`), the player wakes at the hall door, the torch is off, and the
encounter restarts from the machine room door. Nothing is lost: no documents,
no puzzle state.

**Timings:**

- loses interest after 11 s of no sight and no noise
- gives up on a hidden player after 6 s of nobody being visible
- stops, copies one line, listens for 5 s, walks out (state `Listen`, then
  `Retreat`)
- hard safety stop at 95 s, after which it always leaves

**The copied line:** "Nine. Nine. You are standing in my hall." Subtitle
speaker is "a voice in the fog". It is never explained in Chapter 1.

### B14 — After the encounter

- **Consequence:** `KeeperSurvived = true`, `Stage = 5`, hall power restored,
  `EncounterState = "Done"`, `KeeperLeave`, toast "The fog is quiet again."
- **Why the lights come back:** so the player can finish the chapter without a
  second encounter. There is exactly one encounter in Chapter 1.

### B15 — Radio room: documents 6 and 7

- Torn Log Page (under the receiver) and Physician's Note (on the desk).
- The log page gives the frequency (91.5), the date (14 Nov 1981) and the
  "it said the line she was about to say" beat.
- The physician's note gives the "foghorn at different times" beat and the
  reason nobody left: the chief refused to close the station.

### B16 — Power the set (burst 2)

- **Trigger:** E on the radio switch (needs `GeneratorRunning`).
- **Consequence:** `RadioPowered = true`, dial prompt on, readout shows `RECEIVE
  87.0 MHz`, burst 2 plays: Ivar's order to keep the light out and put the nine
  plates away.

### B17 — Tune to 91.5 (burst 3)

- **Rule:** each hold of the dial adds 0.5 MHz, wrapping at 96.0 back to 87.0.
  The readout is a SurfaceGui on the set, so the player can read it across the
  room.
- **At 91.5:** dial prompt off, burst 3 plays. It is the Keeper copying the
  crew, ending with "There are six of you in my hall. Now there are five."
- **Consequence:** `Chapter1Complete = true`, `Stage = 6`, toast
  "Chapter 1 complete."

### B18 — End state

- Journal shows 7/7 documents and 3/3 bursts.
- Objective text: "Chapter 1 complete."
- Open threads for Chapter 2: the station log is still missing, the crew
  quarters are sealed from the inside, the sixth crew member has no name in any
  document, and the voice on 91.5 counted the players.

---

## 5. Shared state contract

Written by the server to `ReplicatedStorage.State` as attributes.

| Key | Type | Set by | Meaning |
| --- | --- | --- | --- |
| `Stage` | number 1-6 | several | chapter progress, never decreases |
| `DocsCollected` | string | JournalService | comma separated ids, sorted |
| `BurstsHeard` | string | JournalService | comma separated ids, sorted |
| `WaterDrained` | bool | MachinesService | boathouse bilge is dry |
| `FuseFound` | bool | MachinesService | spare fuse in hand (group) |
| `FuseInstalled` | bool | GeneratorService | panel live |
| `FuelPrimed` | bool | GeneratorService | fuel in the line |
| `GeneratorRunning` | bool | GeneratorService | engine running |
| `RadioPowered` | bool | RadioService | set warm |
| `RadioFrequency` | number | RadioService | current dial position |
| `BridgeLatched` | bool | MachinesService | span pinned up |
| `BeamMoved` | bool | MachinesService | solo ledge cleared |
| `KeeperSurvived` | bool | KeeperService | encounter finished |
| `EncounterState` | string | KeeperService | Idle, Dormant, Rise, Hunt, Caught, Listen, Retreat, Done |
| `Chapter1Complete` | bool | JournalService | burst 3 heard |

Per-player attributes on the `Player` instance: `Posture`, `LightOn`,
`Battery`, `Hidden`, `HideSpot`.

Checkpoints (server only, shared by the group): `Dock`, `StationHall`.

---

## 6. Solo and co-op differences

| Beat | Co-op | Solo |
| --- | --- | --- |
| Gully crossing | winch + pin, both players across quickly | west ledge and the beam, slower and loud |
| Pump | shared progress, both can pump | six strokes alone |
| Generator | one player can read the card while another works | same, takes longer |
| Journal | shared instantly | same, one reader |
| Encounter | more players means more chance one is lit | one player, one light to manage |
| Radio | one keys the dial, one reads the log | same, slower |

No task requires a specific player. No task locks out a solo player.

---

## 7. What Chapter 2 must pick up

Write Chapter 2 against these, in this order:

1. The crew quarters door opens (it is screwed shut from the inside).
2. The station log is found. It is the object the salvage company wanted.
3. The log's last pages describe the sixth crew member.
4. The radio can transmit for the first time. The Keeper answers immediately.
5. The player learns that the lantern room was lit again after 1981.

Do not explain the Keeper in Chapter 2. Do not give it health. Do not add a
second encounter in the same chapter: one per chapter is the rule from the
direction file.

---

## 8. Build notes for the next person

- Geometry is code: `src/server/World/*.luau`. Coordinates are documented at
  the top of each file.
- Prompts are found by their `Action` attribute in
  `src/server/Services/InteractionService.luau`. Add a handler there when you
  add a machine.
- Adding a document: add it to `src/shared/Documents.luau` and a part with
  `Make.prompt(part, { tag = "ReadDoc", data = { DocId = "..." } })`.
- Adding a radio burst: add it to `src/shared/RadioBursts.luau` and call
  `JournalService.playBurst(player, id)`.
- All tuning numbers live in `src/shared/Config.luau`.
