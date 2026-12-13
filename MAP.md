# BEACON NINE — Chapter 1 map and layout review

This file describes the place that `src/server/World/*.luau` builds at server
start. All numbers are world studs, read from the code, not measured in Studio.
The part counts in section 2.9 and the "it builds" check come from running the
four area builders in Lune, without Studio.

Axes (same as the code):

- **+X is east**, **-Z is north** (towards the station), **+Y is up**.
- Sea level is `y = 0`. The island surface is `y = 4`. Floors inside the
  station and the boathouse are `y = 4`. Ceilings are `y = 14` (station) and
  `y = 16` (boathouse).

Scale: one ASCII cell is about **5 studs**. The drawing is a schematic: use
the coordinate table below for exact placement.

---

## 1. Top-down layout, north up

```
              NORTH  (-Z)                                        x
                 ^                                              -45 ... +45
   z = -55       |
                 |                                     [A]  aerial mast (30, -52)
   z = -50  +----+-------------------------------------------+
            |  MACHINE ROOM        |       RADIO ROOM        |
            |  generator  (2,-40)  |  console      (24,-46)  |
   z = -40  |  breaker    (-5,-36) |  desk + 2 docs (18,-40) |
            |  stair door (8,-47)  |  stool        (23,-42)  |
   z = -31  +------[7 stud]--------+------[7 stud]-----------+
            |                                                |
            |                    HALL                        |
            |   table + 9 plates (21,-20)                    |
   z = -20  |   hall lantern     (12,-24)  *                |
            |   counter          (29,-20)                    |
            |   locker           (32,-12)                    |
   z =  -9  +-----------[ front door, 6 stud ]---------------+
            |                                                |
   z =  -8  |             forecourt  (11, -4)                |
   z =   0  +------------------------------------------------+
                        |                    apron (11, 4)
   z =   8  +-----------[  bridge span, 20 stud  ]-----------+
            |                                                |
            |    open gully, water at y = 1.8                |
   z =  28  +------------------------------------------------+
            |              gravel path, sign (6, 36)         |
   z =  40  +------------------------------------------------+
            |                                                |
            |  rock, beach (top y = 4.4)                     |
   z =  53  +---[ boathouse  (-16, 42) ]---------------------+
            |                                                |
   z =  68  +------------------------------------------------+
            |   boardwalk, 14 wide, top y = 4.0              |
   z =  80  |   [spawn]  (0, 88)                             |
   z =  93  +------------------------------------------------+
            |                                                |
   z = 110  |              boat  (0, 110)                    |
   z = 123  +------------------------------------------------+
```

The west ledge is a separate strip, west of the gully, and it is the solo
route:

```
   z = 0    +--[ causeway, 29.5 long, x -30.5 .. -1 ]---> apron
            |
   z = 2    | W
            | E      rock wall on the inside (x -30.6 .. -28.6)
   z = 28   | S      lamp (x -30.9, z 20)
            | T      fallen beam (x -33, z 17)
            |        ledge, 5 wide, x -35.5 .. -30.5, top y = 4.0
            |        rail on the sea side (x -35.2)
            +--------------------------------------------
   z = 28   joins the landing rock at x -33, z 28
```

### Route, spawn to radio room

```
dock (0, 4.0, 88)
  -> boardwalk north, z 93 to 67
  -> rock top y = 4.0, beach y = 4.4, z 68 to 53
  -> gravel path y = 4.4, z 40 to 28
  -> footbridge y = 4.45 (span up), z 28 to 8      solo: west ledge instead
  -> apron y = 4.4, z 8 to 0
  -> forecourt y = 4.4, z 0 to -8
  -> front door, opening x 4 .. 10, y 4 to 11
  -> hall floor y = 4, z -8 to -30
  -> rear door, opening x 20 .. 27 (radio) or x 1 .. 8 (machine)
  -> radio room, floor y = 4, z -31 to -47.5
```

Solo route on the west side:

```
rock at x -33, z 28 -> ledge y = 4.0, z 28 to 0 -> drag the beam at z 17
  -> causeway y = 4.0, z -2 to 2 -> apron y = 4.4 -> forecourt -> front door
```

---

## 2. Areas and props

Positions are part centres. Sizes are `X × Y × Z`. "Light" means the part
carries a PointLight with the range and brightness shown.

### 2.1 Dock and landing

| Name | Position (X, Y, Z) | Size | Purpose |
| --- | --- | --- | --- |
| Sea | 0, 0, 0 | 900 × 1 × 900 | Flat water plane, no collision |
| LandingRockSouth | 0, -8, 60.5 | 86 × 24 × 15 | Rock under the beach and the path |
| LandingRockNorth | 0, -8, 29.5 | 86 × 24 × 3 | Rock south of the gully |
| LandingRockEast | 20.5, -8, 42 | 45 × 24 × 22 | Rock east of the boathouse |
| LandingRockWest | -36.5, -8, 42 | 13 × 24 × 22 | Rock west of the boathouse |
| Beach | -4, 4.2, 62 | 40 × 0.4 × 14 | Wet gravel between the dock and the boathouse |
| Boardwalk | 0, 3.5, 80 | 14 × 1 × 26 | The landing deck, top y = 4.0 |
| DeckBoard × 27 + nail heads | 0, 3.90, 80 | 13.7 × 0.22 × 0.80 each | Real deck boards, 0.13 gaps, flush with the deck top |
| DeckPiling × 8 | ±5.5, 1.5, 70 / 77 / 84 / 91 | 0.8 × 3 × 0.8 | Supports under the deck |
| Rail × 2 | ±6.6, 6.2, 80 | 0.3 × 0.3 × 24 | Low handrail |
| RailPost × 14 | ±6.6, 5.1, 68 … 92 | 0.3 × 2.2 × 0.3 | Rail posts |
| LampPost | -6, 8, 74 | 0.5 × 8 × 0.5 | Dock lamp post |
| LampHead | -6, 12.2, 74 | 1.2 × 0.5 × 1.2 | Light: 36 range, 1.8, warm |
| CranePlatform | 12, 3.5, 76 | 10 × 1 × 16 | Stone apron for the crane and the crates |
| CranePiling × 3 | 16, 1.5, 70 / 77 / 84 | 0.8 × 3 × 0.8 | Supports under the crane apron |
| CranePost | 9, 10.5, 76 | 2 × 13 × 2 | Crane mast |
| CraneFoot | 9, 4.3, 76 | 4 × 0.6 × 4 | Crane base |
| CraneJib | 9, 16.4, 72.5 | 2 × 0.8 × 9 | Crane arm, reaches north |
| CraneCable | 9, 12.8, 69 | 0.15 × 7 × 0.15 | Cable from the jib |
| CraneHook | 9, 9.2, 69 | 0.8 × 0.8 × 0.8 | Hook |
| DispatchNotice | 7.9, 10, 76 | 2.2 × 3 × 0.1 | Document 1, on the crane post face |
| SupplyCrateA/B/C (model) | 13.3 / 13.6 / 13.9, 4.0, 81 / 76 / 71 | 4.05 × 3.12 × 4.01 | Salvage crates, the built WoodenCrate model at scale 1.9 |
| CoiledRope (model) | 9.5, 4.0, 70.5 | 2.91 × 0.80 × 2.81 | Rope coil by the crane foot |
| OilDrum (model) | -5.4, 4.0, 84 | 2.00 × 3.94 × 1.99 | Drum on the boardwalk, clear of the spawn |
| Hull | 0, 2.4, 110 | 12 × 4.5 × 26 | The boat, the way back |
| HullStripe | 0, 4.2, 110 | 12.2 × 1 × 4 | Paint band |
| Cabin | 0, 7, 106 | 8 × 5 × 9 | Wheelhouse |
| CabinWindow | 0, 8, 101.6 | 6.4 × 1.6 × 0.2 | Cabin glass |
| Mast | 0, 11.5, 114 | 0.4 × 14 × 0.4 | Mast |
| BoatLamp | 0, 18.9, 114 | 0.8 × 0.8 × 0.8 | Light: 24 range, 1.2, warm |
| Bollard | 5, 4.6, 92 | 0.8 × 1.2 × 0.8 | Mooring bollard at the deck end |
| MooringLine | 5, 4.6, 97 | 0.2 × 0.2 × 12 | Rope from the bollard to the hull |
| LandingSpawn | 0, 4.5, 88 | 8 × 1 × 8 | Spawn, bottom exactly on the deck |

Detail on the landing (look pass): the deck is 27 separate boards with 0.13
stud gaps over the dark slab, 27 pairs of nail heads, kerb and fascia boards,
seven joists and two ledgers. Every piling carries an iron shoe, a cap and a
bolt row, and the piles are X braced. Three cast bollards stand at the deck end
with a slack laid line to the boat. A fender tyre of 12 ring segments hangs on
a chain, and a nine rung iron ladder runs from the west edge to the water. The
shore is a rim of 33 rotated blocks and 9 cap wedges, six boulders, ten weed
patches, four waterline stain bands and nine stones on the beach. A six post
fence with one snapped post and a hanging rail stands north east of the beach.
The crane has a bolted base plate, four gussets, a rivet row up the post, a jib
end plate, a sheave with two cheeks and a hook with a shackle. The boat has six
hull ribs, gunwale caps, two rubbing strakes, two bollards and a framed cabin
window. All of it is non-collidable.

### 2.2 Path, gully and the ledge

| Name | Position (X, Y, Z) | Size | Purpose |
| --- | --- | --- | --- |
| GullyFloor | 6, -0.2, 14 | 94 × 4 × 30 | Gully bottom, top y = 1.8 |
| GullyWater | 6, 1.5, 14 | 94 × 0.6 × 30 | Water surface at the gully floor |
| GullyStep × 2 | 6, 2.5, 26.5 and 6, 2.5, 1.5 | 14 × 1.4 × 3 | Steps out of the gully |
| Approach | 6, 4.2, 34 | 14 × 0.4 × 12 | Gravel path from the rock to the bridge |
| StationApron | 11, 4.2, 4 | 26 × 0.4 × 8 | North bank, wide enough for the bridge and the pin |
| WestLedge | -33, 3.5, 14 | 5 × 1 × 28 | Solo route, top y = 4.0 |
| LedgeBase | -33, 2.4, 14 | 5 × 1.2 × 28 | Rock under the ledge |
| LedgeCauseway | -15.75, 2.9, 0 | 29.5 × 2.2 × 4 | Link from the ledge to the apron |
| LedgeRail | -35.2, 6.4, 14 | 0.25 × 0.25 × 28 | Rail on the sea side |
| LedgeRailPost × 7 | -35.2, 5.2, 1 … 25 | 0.25 × 2.6 × 0.25 | Rail posts |
| FallenBeamA | -33, 4.6, 17 | 12 × 1.2 × 1.2 | Blocks the ledge until dragged |
| FallenBeamB | -32.5, 5.6, 18 | 10 × 1 × 1 | Second beam, on top of A |
| LedgeWall | -29.6, 7.9, 15 | 2 × 12.2 × 26 | Rock wall on the inside of the ledge |
| LedgeLamp | -30.9, 6, 20 | 0.6 × 1 × 1 | Light: 20 range, 1.3, warm |
| Footbridge (Plank1 … Plank10) | 6, 4.2, 9.0 … 27.0 | 8 × 0.5 × 1.5 each | Span, z 8 to 28, top y = 4.45, `PrimaryPart` Plank5 |
| BridgeHandrail × 2 + posts | 2 and 10, 5.6, 8 / 28 | 3 rope strands + 4 corner posts | Handrail and end posts, children of the span |
| Chain × 2 | 2 and 10, 8.2, 18 | 0.2 × 8 × 0.2 | Chains from the span |
| BridgeWinch (model) | 16.6, 4.0, 33.2 | 6.53 × 5.23 × 4.10 | Drum winch, the built DockWinch model at scale 0.65 |
| WinchPost (hidden) | 16, 8, 31 | 2 × 8 × 2 | Prompt holder. Invisible, no collision |
| WinchDrum (hidden) | 16, 8.6, 31.6 | 3.2 × 3.2 × 1.2 | Invisible, replaced by the model drum |
| WinchCrank (hidden) | 16.8, 8.6, 32.4 | 0.4 × 4 × 0.4 | Invisible, replaced by the model crank |
| BridgeNotice | 16.6, 7.0, 31.13 | 2 × 2.6 × 0.1 | Document 3, on the winch's south face |
| SpareLantern (model) | 4.4, 4.4, 37.5 | 1.34 × 2.63 × 1.23 | Spare storm lantern at the split |
| PinPost | 11.5, 7, 2 | 1.2 × 6 × 1.2 | Pin post on the apron |
| BridgePin | 11.5, 10, 2 | 0.6 × 1.4 × 0.6 | Latch for the span |
| RouteSign | 6, 7, 36 | 4 × 2 × 0.2 | Blank board at the split: raised border, back batten, chipped corner, no letters |
| SignPost | 6, 6.9, 36.3 | 0.4 × 5 × 0.4 | Sign post |
| SignLamp | 6, 5.3, 36.3 | 0.8 × 1 × 0.8 | Light: 18 range, 1.2, warm |

Detail on the path (look pass): both gully walls carry three cut stone courses
over rough blocks, a dark wet band under the waterline and a salt line above
it. Each gully step has a worn nose and an iron staple, with weed at the water.
The ledge has a rock face of 84 blocks in seven courses, an overhanging shelf,
16 loose stones and 12 small fallen rocks under the beam, all outside the 5
stud walking width. Every ledge rail post has a bracket plate, two bolts and a
cap, with a sagging chain in each of the six bays and one broken wire. The
span is ten boards with nail heads, two stringers, two end straps, four corner
posts with caps, two cross braces and three sagging rope strands per side. The
route sign is a blank board. The winch stands on a concrete pad with six bolts,
and the pin post has a ground anchor and a chain. All of it is non-collidable.

### 2.3 Boathouse

| Name | Position (X, Y, Z) | Size | Purpose |
| --- | --- | --- | --- |
| BoathouseBase | -16, 1.75, 42 | 28 × 2.5 × 22 | Foundation from the sea to the floor |
| BoathouseFloor | -16, 3.5, 42 | 28 × 1 × 22 | Floor, top y = 4.0 |
| WallWest | -30, 10, 42 | 1 × 12 × 22 | West wall |
| WallNorth | -16, 10, 31.5 | 29 × 12 × 1 | North wall, window in it |
| WallSouthWest | -23.75, 10, 52.5 | 13.5 × 12 × 1 | South wall, west of the boat door |
| WallSouthEast | -2.5, 10, 52.5 | 2 × 12 × 1 | South wall, the south-east corner pier |
| SouthDoorHeader | -10.25, 13.7, 52.5 | 13.5 × 4.6 × 1 | Header over the 13.5 stud boat door |
| WallEastA | -2, 10, 34 | 1 × 12 × 5 | East wall, south of the door |
| WallEastB | -2, 10, 51.75 | 1 × 12 × 2.5 | East wall, north of the door |
| EastDoorHeader | -2, 13.7, 43.5 | 1 × 4.6 × 14 | Header over the 14 stud east door |
| Roof | -16, 16.5, 42 | 30 × 1 × 24 | Roof |
| Rafter × 5 | -16, 15.9, 33 … 51 | 28 × 0.5 × 0.5 | Rafters |
| WindowGap | -22, 11, 31.3 | 6 × 4 × 0.4 | Window opening |
| Shutter | -22, 12.6, 32.8 | 6 × 4 × 0.3 | Shutter on one hinge |
| Bilge | -16, 4.575, 42 | 26 × 1.15 × 20 | Water, drops with the pump |
| DrainPipe | -29, 5, 50 | 1 × 1 × 1 | Drain on the west wall |
| HandPump (model) | -26, 4.0, 46 | 5.80 × 4.04 × 3.90 | The built WaterPump model at scale 2.0 |
| PumpHousing (hidden) | -26, 6, 46 | 3 × 4 × 3 | Prompt holder. Invisible, no collision |
| PumpHandle (hidden) | -26, 8.5, 44.4 | 0.4 × 5 × 0.4 | Invisible, replaced by the model lever |
| PumpLamp | -29.2, 8, 46 | 0.6 × 1 × 1 | Light: 28 range, 1.9, warm |
| HandoverNote | -23.05, 6.6, 46 | 2 × 2.6 × 0.1 | Document 2, on the pump's east face |
| Bench | -8, 6.4, 35 | 7 × 0.4 × 2.4 | Work bench |
| BenchLeg × 4 | -11.2 and -4.8, 5.1, 34.2 and 35.8 | 0.4 × 2.2 × 0.4 | Bench legs |
| BenchLamp | -6.4, 7.2, 35 | 0.8 × 1.2 × 0.8 | Light: 34 range, 2.4, warm |
| TapeMachine | -9.5, 7.2, 35 | 2.4 × 1.2 × 1.6 | Radio burst 1 |
| TapeReel | -10.1, 7.4, 35.85 | 0.5 × 0.5 × 0.2 | Reel on the tape machine |
| Toolbox | -24, 4.7, 37 | 3 × 1.4 × 1.8 | Spare fuse, under water until pumped |
| Shelf | -24, 7, 35.5 | 7 × 0.3 × 2 | Shelf |
| ShelfPost × 2 | -27.3 and -20.7, 5.5, 35.5 | 0.3 × 3 × 0.3 | Shelf supports |
| PaintTin × 3 | -24 / -22 / -20, 7.85, 35.5 | 1.2 × 1.4 × 1.2 | Tins on the shelf |
| Oar | -3.4, 8.5, 46 | 0.4 × 9 × 0.3 | Oar leaning on the east wall |
| Buoy | -27, 5.1, 40 | 1.6 × 2.2 × 1.6 | Buoy on the floor |
| PorchLamp | -1.2, 10, 38 | 0.6 × 1 × 1 | Light: 32 range, 2.4, warm, beside the door |

Detail in the boathouse (look pass): the floor is 25 boards with gaps and nail
heads, two of them rotten, with a flush threshold at the door. Nineteen courses
of cladding run on both faces of all four walls, split around the window and
the doorway, with 22 battens, four corner posts, wall plates and a salt bloom
band at the bilge line. Six piles with shoes, caps and bolt rows carry the
corners, joined by four cross braces. The window has a frame, two mullions, a
dull pane, a projecting sill with a drip bead and two brackets. The door has
jambs, a head, a lintel, architrave, a seven board leaf on the north jamb with
three hinge barrels and pins, a ring handle on a back plate, a latch bar and a
kick plate; the leaf lies against the inside wall, so the 11 stud opening stays
clear. The roof has 26 corrugated ridges, a lap band, two flashings, three nail
rows, a gutter with brackets and two downpipes. The bench gained a tool board
with four hangers, a vice and a bench stop. All of it is non-collidable.

### 2.4 Station exterior and shell

| Name | Position (X, Y, Z) | Size | Purpose |
| --- | --- | --- | --- |
| StationFloor | 14, 3.5, -28 | 40 × 1 × 40 | Floor, top y = 4.0 |
| Forecourt | 11, 4.2, -4 | 26 × 0.4 × 8 | Ground from the apron to the door |
| MachineGrate | 4, 4.1, -39 | 18 × 0.2 × 17 | Metal deck in the machine room |
| WallSouthA | -1, 9, -8 | 10 × 10 × 1 | South wall, west of the door |
| WallSouthB | 22, 9, -8 | 24 × 10 × 1 | South wall, east of the door |
| FrontDoorHeader | 7, 12.5, -8 | 6 × 3 × 1 | Header over the 6 stud door |
| HallWindow × 2 | 2 and 30, 10, -7.3 | 4 × 4 × 0.4 | Windows on the inside face |
| WindowBoard × 6 | 2 and 30, 8.8 / 10 / 11.2, -8.65 | 4.4 × 0.6 × 0.3 | Boards outside the windows |
| WallEast | 34, 9, -28 | 1 × 10 × 40 | East wall |
| WallWest | -6, 9, -28 | 1 × 10 × 40 | West wall |
| WallNorth | 14, 9, -48 | 40 × 10 × 1 | North wall |
| Roof | 14, 14.5, -28 | 40 × 1 × 40 | Roof, ceiling at y = 14 |
| FrontDoor | 4.2, 7.5, -5.2 | 5.6 × 7 × 0.3 | Door leaf, folded back into the hall |
| HallRearA | -2.5, 9, -30 | 7 × 10 × 1 | Rear wall west of the machine door |
| HallRearB | 14, 9, -30 | 12 × 10 × 1 | Rear wall between the doors |
| HallRearC | 30.5, 9, -30 | 7 × 10 × 1 | Rear wall east of the radio door |
| MachineDoorHeader | 4.5, 12.5, -30 | 7 × 3 × 1 | Header over the 7 stud machine door |
| RadioDoorHeader | 23.5, 12.5, -30 | 7 × 3 × 1 | Header over the 7 stud radio door |
| MachineRadioWall | 14, 9, -39 | 1 × 10 × 17 | Wall between the two back rooms |
| HallLightA | 6, 13.4, -14 | 1.2 × 0.4 × 1.2 | Generator light, 26 range, 1.1 |
| HallLightB | 20, 13.4, -24 | 1.2 × 0.4 × 1.2 | Generator light, 26 range, 1.0 |
| MachineLight | 2, 13.4, -34 | 1.2 × 0.4 × 1.2 | Generator light, 24 range, 1.0 |
| RadioLight | 24, 13.4, -39 | 1.2 × 0.4 × 1.2 | Generator light, 22 range, 1.1 |
| ShedWorkLight | 2, 12.6, -40 | 1.4 × 0.3 × 1.4 | Always on, 22 range, 1.5 |
| RadioWorkLight | 18, 12.6, -40 | 1.4 × 0.3 × 1.4 | Always on, 20 range, 1.4 |
| AerialBase | 30, 2, -52 | 3 × 4 × 3 | Rock plinth for the mast |
| AerialMast | 30, 19, -52 | 0.6 × 30 × 0.6 | Radio mast outside the north wall |

Detail on the station (look pass): a plinth course of 73 blocks runs round the
outside of the building with a gap at the front door, a 48 block drip course
runs under the roof line, and 80 quoins stack up the four outside corners.
Both hall windows have a stone surround, a lintel, a sill, a four bar frame,
two mullions, a transom and dirty glass. The front door has dressed jambs, a
stone lintel, three hinge barrels with pins, a ring handle, a kick plate and a
coat hook. The machine room grate is 26 real slats on two rails and four
bearers with 32 bolts; a wall pipe run has six collars and saddles, a riser and
an eight segment valve wheel; a conduit run has eight saddles and three
junction boxes; the fuse board has a hinged door with two hinge barrels, a
latch, six fuse carriers with brass caps and a blank label plate. The radio
room gained a wall board, four conduit drops, a cable tray, a headset, a chair
and a framed north window. The hall gained a dado rail, a skirting, a coat rail
with three hooks, a blank notice board and two wall lamps that are off. The
aerial mast has four lattice legs, two levels of bracing, four stays with
turnbuckles and anchors, three insulator rings, ten ladder rungs and two paint
bands. All of it is non-collidable.

### 2.5 Hall

| Name | Position (X, Y, Z) | Size | Purpose |
| --- | --- | --- | --- |
| TableTop | 21, 7.4, -20 | 12 × 0.3 × 4 | Long table |
| TableLeg × 4 | 15.8 / 26.2, 5.75, -21.4 / -18.6 | 0.4 × 3.3 × 0.4 | Table legs |
| Plate × 9 | 18 / 21 / 24, 7.63, -20.6 / -19.4 / -18.2 | 0.16 × 1.4 × 1.4 | Nine places set |
| ChairSeat / ChairBack / ChairLeg × 6 | 16 / 20 / 24, 5.8, -22.8 or -17.2 | 2 × 0.3 × 2 / 2 × 3 × 0.25 / 1.6 × 1.65 × 1.6 | Six chairs |
| ChiefChairSeat / Back / Leg | 30, 5.8, -14 / 30, 7.4, -13.2 / 30, 4.825, -14 | 2.2 × 0.3 × 2.2 / 2.2 × 3.2 × 0.3 / 1.8 × 1.65 × 1.8 | The chief's chair, facing the window |
| StewardNote | 25.9, 7.6, -20 | 2.2 × 0.1 × 2.8 | Document 4, flat on the table |
| HallCounter | 29, 6.75, -20 | 2.5 × 5.5 × 10 | Cover, blocks the Keeper's eye line |
| CounterTop | 29, 9.65, -20 | 3 × 0.3 × 10.6 | Counter top |
| HallLantern | 12, 11.4, -24 | 1.6 × 2.2 × 1.6 | Lantern, light 30 range, 1.6, own switch |
| LanternCage | 12, 12.5, -24 | 2 × 0.3 × 2 | Cage |
| LanternHook | 12, 13.6, -24 | 0.2 × 3 × 0.2 | Hook to the ceiling |
| WetCoat | 2.5, 9, -8.6 | 2.4 × 4 × 0.6 | Coat by the door |
| LockerBack / Sides / Top | 33.6, 7.3, -12 / 32, 7.3, -14.2 and -9.8 / 32, 10.75, -12 | 0.3 × 6.6 × 4.4 / 3.2 × 6.6 × 0.3 / 3.4 × 0.3 × 4.6 | Hiding place, 1.85 m |
| LockerDoor (Model) | hinge 30.6, 7.2, -14.1 | 0.25 × 6.3 × 4.2 | Door, hinged, swings 0.7 s, no collision |
| HidePoint | 32.8, 4.1, -12 | 2 × 0.2 × 2 | Invisible hide trigger |
| CrewQuartersDoor (Model) | hinge 33.6, 7.5, -20 | 0.3 × 7 × 4 | Locked. Hinged, shivers on a try, never opens |
| CrewDoorSign | 33.3, 10.6, -18 | 0.2 × 1.6 × 4.4 | Sign on the sealed door |

### 2.6 Machine room

| Name | Position (X, Y, Z) | Size | Purpose |
| --- | --- | --- | --- |
| DieselGenerator (model) | 2.86, 4.2, -40 | 3.70 × 5.00 × 7.57 | The built DieselGenerator model at scale 1.279, turned 90° |
| Generator (hidden) | 2, 6.5, -40 | 6 × 5 × 9 | Casing shell. Invisible, keeps the Metal surface and the refs |
| GeneratorTop (hidden) | 2, 9.2, -40 | 6.4 × 0.4 × 9.4 | Invisible, replaced by the model casing |
| ExhaustStack (hidden) | 4.4, 12, -44 | 1.2 × 6 × 1.2 | Invisible: the model has its own head and pipes |
| CoalBucket (model) | -0.4, 4.2, -43.0 | 1.60 × 1.81 × 1.68 | Coal bucket beside the fuel tank |
| FresnelLens (model) | 11.5, 4.2, -44.5 | 3.28 × 3.39 × 3.28 | Lens in store at the foot of the sealed lantern stair |
| FuelTank | -3, 5.2, -44 | 3 × 2.4 × 3 | Tank |
| FuelLine | -3, 6.4, -44 | 3 × 0.4 × 0.4 | Pipe on the tank |
| FuelValve | -3, 7.4, -44 | 0.4 × 2.2 × 2.2 | Valve, turns the fuel on |
| Flywheel | 5.2, 7, -38 | 4 × 4 × 1 | Wheel on the generator face |
| CrankHandle | 5.9, 7, -37 | 0.4 × 3.4 × 0.4 | Crank, hold 4 seconds |
| BreakerPanel | -5.3, 8.5, -36 | 0.5 × 5 × 4 | Panel on the west wall |
| PanelDoor | -4.95, 8.5, -36 | 0.2 × 4.6 × 3.6 | Panel door |
| FuseSocket | -4.8, 9.4, -36 | 0.4 × 1.2 × 1.2 | Main fuse socket |
| MachineryCard | -4.8, 7.3, -37 | 0.1 × 2.6 × 2 | Document 5, on the panel door |
| PipeRun | 5, 11.8, -47.2 | 17 × 0.6 × 0.6 | Pipe on the north wall |
| PipeBracket × 4 | -2 / 3 / 8 / 13, 11, -47.2 | 0.3 × 1.2 × 0.6 | Brackets |
| LanternStairDoor | 8, 7.5, -47.4 | 4 × 7 × 0.3 | Locked, welded shut |
| StairSign | 8, 11.8, -47.3 | 4 × 1.2 × 0.2 | Sign over the stair door |

### 2.7 Radio room (chapter goal)

| Name | Position (X, Y, Z) | Size | Purpose |
| --- | --- | --- | --- |
| RadioConsole | 24, 6.2, -46 | 8 × 4.4 × 3 | Operating bench under the receiver |
| ConsoleTop | 24, 8.5, -46 | 8.4 × 0.3 × 3.4 | Bench top, y 8.65: the receiver stands on it |
| RadioReceiver (model) | 24, 8.65, -46 | 4.98 × 2.48 × 2.68 | The built MaritimeRadioReceiver model at scale 2.5 |
| RadioDisplay | 24, 7.6, -44.4 | 4 × 1.6 × 0.2 | SurfaceGui readout |
| RadioSwitch | 27, 8.7, -45.4 | 1 × 1 × 0.6 | Power switch |
| RadioDial | 21, 7.4, -44.3 | 0.4 × 2 × 2 | Tuning dial on the front face |
| RadioSpeaker | 29, 8.4, -45.6 | 2.4 × 2.4 × 0.6 | Speaker grille |
| RadioDesk | 18, 7, -40 | 5 × 0.4 × 3 | Desk with the two documents |
| DeskLeg × 4 | 15.8 / 20.2, 5.5, -41.2 / -38.8 | 0.3 × 2.8 × 0.3 | Desk legs |
| LogPage | 16.7, 7.26, -40 | 2 × 0.1 × 2.2 | Document 6, flat on the desk |
| DoctorNote | 19.2, 7.26, -40 | 1.8 × 0.1 × 2 | Document 7, flat on the desk |
| Stool | 23, 6.4, -42.4 | 1.6 × 0.4 × 1.6 | Stool |
| StoolLeg | 23, 5.1, -42.4 | 0.3 × 2.2 × 0.3 | Stool leg |
| RadioCable | 27.8, 11, -47.2 | 0.15 × 12 × 0.15 | Cable from the set to the roof |

### 2.8 Built models

Ten models live in `assets/models/` and come into the place through Rojo at
`ReplicatedStorage.Assets.Models`. `src/server/World/Models.luau` clones each
one, scales it, turns it and stands it on the surface below: the model's
bottom face is read from its bounding box, so no model floats or sinks. The
position below is the point where the model's bottom face sits.

| Model | Base position (X, Y, Z) | Scale | Size after scale | Where |
| --- | --- | --- | --- | --- |
| DieselGenerator | 2.86, 4.2, -40 | 1.279 | 3.70 × 5.00 × 7.57 | Machine room grate, turned 90° so the length runs north |
| WaterPump | -26, 4.0, 46 | 2.0 | 5.80 × 4.04 × 3.90 | Boathouse, west wall, in the bilge |
| DockWinch | 16.6, 4.0, 33.2 | 0.65 | 6.53 × 5.23 × 4.10 | Path, south bank, east of the bridge |
| MaritimeRadioReceiver | 24, 8.65, -46 | 2.5 | 4.98 × 2.48 × 2.68 | Radio room, on the bench top |
| FresnelLens | 11.3, 4.2, -44.5 | 0.55 | 3.28 × 3.39 × 3.28 | Machine room, foot of the sealed lantern stair |
| WoodenCrate × 3 | 13.3 / 13.6 / 13.9, 4.0, 81 / 76 / 71 | 1.9 | 4.05 × 3.12 × 4.01 | Dock, crane apron |
| OilDrum | -5.4, 4.0, 84 | 1.3 | 1.91 × 4.03 × 1.91 | Dock boardwalk, west of the spawn |
| CoiledRope | 9.5, 4.0, 70.5 | 1.4 | 2.88 × 0.80 × 2.81 | Dock, by the crane foot |
| CoalBucket | -0.4, 4.2, -43.0 | 1.3 | 1.60 × 1.89 × 1.64 | Machine room, beside the fuel tank |
| Lantern | 4.4, 4.4, 37.5 | 1.4 | 1.37 × 2.62 × 1.29 | Path, at the split by the sign |

There is no lantern room in Chapter 1: the lantern stair is welded shut for
Chapter 3. The Fresnel lens therefore stands in store on the machine room
grate, at the bottom of that stair, ready to move when the room is built.

### 2.9 Prop part budget

The look pass built the ten models at 98 to 249 parts each, 1,744 in all,
which is a draw call for every part. The target is 900. `tools/lite.py` now
thins the micro detail (rivets, bolt heads, nail heads, doubled faces, blocks
that sit inside another block), merges touching blocks of one colour along one
axis, and trims the smallest parts last. It never touches a part that reaches
the bounding box, so the silhouette, the pivot, the materials and the overall
size are unchanged: every placement in `Models.luau` and every id still works.
Re-run `python tools/lite.py` and then `python tools/build_rbxm.py` after any
`tools/model_*.py` change, or the counts go back up.

| Model | Parts before | Parts after | Size (studs, unchanged) |
| --- | --- | --- | --- |
| WoodenCrate | 98 | 46 | 2.13 × 1.64 × 2.11 |
| OilDrum | 136 | 75 | 1.69 × 4.31 × 1.47 |
| CoiledRope | 157 | 85 | 2.18 × 0.53 × 1.96 |
| CoalBucket | 126 | 70 | 1.49 × 2.05 × 1.23 |
| Lantern | 117 | 74 | 1.27 × 2.26 × 0.92 |
| WaterPump | 191 | 95 | 2.90 × 2.11 × 2.26 |
| DieselGenerator | 244 | 125 | 6.00 × 4.00 × 2.89 |
| DockWinch | 248 | 125 | 14.14 × 8.05 × 7.42 |
| MaritimeRadioReceiver | 178 | 95 | 1.96 × 0.99 × 1.11 |
| FresnelLens | 249 | 110 | 7.33 × 10.53 × 5.96 |
| **Total** | **1,744** | **900** | |

Every model still has exactly one collidable root and no part under 0.05
studs. Six placements were also more than 20 % off a real object against a 5
stud player, and were re-scaled in `Models.luau`: rope 1.4 to 0.9, drum 1.3 to
1.15, lantern 1.4 to 0.7, winch 0.65 to 0.78, coal bucket 1.3 to 1.0 and the
radio receiver 2.5 to 1.0.

World part counts below were measured in Lune during the look pass and have
not been re-measured for this pass, which added the boundary volumes, the kerbs,
the bilge hatch and the fence gate.

| Area | Parts | Collidable |
| --- | --- | --- |
| Dock and landing | 616 | 50 |
| Boathouse | 588 | 39 |
| Path, gully and ledge | 749 | 29 |
| Station, hall, machine room, radio room | 676 | 107 |
| **World total** | **2,629** | **225** |
| Ten models, in `ReplicatedStorage` (was 1,744) | 900 | 10 |

So a running server holds about 6,100 parts: the 2,629 world parts, the ten
model templates and their ten clones. That is well under the 40,000 budget.
Only 225 parts collide: the surfaces the player walks on, the walls, the doors
and the props that must be solid. Every new detail part is non-collidable.

---

## 3. Check list

Each line is a check, the result, and the fix when it failed. A "joint" means
one part is meant to sit on or in another (a leg in a table top, a wall into a
wall); those are not counted as overlaps.

| # | Check | Result |
| --- | --- | --- |
| 1 | No two solid parts overlap | **PASS** (joints excepted). "Solid" means collidable: the look pass adds only non-collidable detail, so the 2,629 part count does not add one new collision. The detail sits in or on its host (boards in the deck slab, cladding on a wall, a plinth on a wall face), which is a joint, not an overlap. Fixed: the boathouse floor was 1 stud inside the landing rock (rock split into four blocks, plus a foundation); the boat hull crossed the boardwalk at z 91–93 (boat moved to z 97–123); the bridge span was 28 studs in a 20 stud gap and clipped the apron and the path (span now 20, z 8–28); the radio dial was inside the console cabinet (moved to the front face); the hall window panes were inside the south wall (moved to the inner face); the dispatch notice, handover note and machinery card were slabs through their frames (turned to lie on the face); four documents stood through the table and desk tops (laid flat). |
| 2 | Nothing floats | **PASS** (models included: each one is dropped by its own bounding box onto the surface below, and the four shells they replace are hidden). Fixed: the deck had no supports past the rock (8 pilings); the crane, jib and three crates hung over open sea (crane apron plus 3 pilings); the bench, the shelf and nine chairs had seats with no legs (legs added); the locker top hung 3.75 studs above its sides (now at 8.65); the stool seat was 0.9 above its leg (leg raised); the flywheel and crank handle were 0.5–0.8 off the generator (moved onto its face); the breaker panel, its door, the fuse socket and the card were 0.6–1 stud off the wall (moved onto the wall face); the fuel line and valve hung at y = 10 (now on the tank top); the pipe run was 0.2 off the wall (moved onto it); the radio cable hung in the air (moved onto the set); the aerial mast stood on nothing (rock plinth added); the shutter and drain pipe were off their wall (moved); the toolbox, buoy and paint tins were 0.2–0.5 above their surface (lowered); the ledge hung 1.2 over the gully (base added); the last rail post was past the ledge end (loop shortened); the ledge wall hung 2.2 over the gully floor (extended down); the dropped bridge planks and the gully water floated above the floor (lowered); the bridge pin post stood in the air at z = −2 (moved onto the apron at z = 2); the route sign floated 1.6 above the path (post added); the dragged beams were thrown off the ledge into the air (now laid on the ledge along the wall). Every new detail part is fixed by contact to a host part: boards in their slab, cladding on its wall, a rim on its drum. Nothing new hangs free. |
| 3 | No gaps in the walking route, spawn to radio room | **PASS** (after two fixes). The route from the deck to the radio room was broken twice: an 8 stud hole between the apron (z 0–8) and the station floor (z −8), and the west ledge ended at z = 0 with nothing to walk east on. Fixed with the `Forecourt` slab (z −8–0) and the `LedgeCauseway` (z −2–2, x −30.5 to −1). Also fixed: the apron was 20 wide, so 2 studs of the bridge landing opened into the gully (now 26 wide, x −2–24). Heights on the route: deck 4.0, beach 4.4, path 4.4, span 4.45, apron 4.4, forecourt 4.4, station floor 4.0. Every step is 0.45 or less. |
| 4 | Every door opening at least 6 studs wide and clear | **PASS**. Boathouse east door: 11 wide (z 39.5–50.5), 8 high. Station front door: 6 wide (x 4–10), 7 high. Hall rear machine door: 7 wide (x 1–8). Hall rear radio door: 7 wide (x 20–27). Fixed: both rear doors were 5 wide; the boathouse header was 8 wide over a 9 wide opening. All four openings are clear of props. The two sealed doors (crew quarters 4 wide, lantern stair 4 wide) are not openings: they do not move. |
| 5 | Every interactable reachable and in front of the player | **PASS**. Distance is from the closest valid standing spot to the part centre: dispatch notice 3, handover note 2, bridge notice 4, steward's note 3, machinery card 1, log page 2, physician's note 2, radio dial 2, radio switch 2, pump housing 2, toolbox 3, tape machine 2, winch post 2, bridge pin 3, fallen beam 3, breaker panel 2, fuse socket 3, fuel valve 2, crank handle 1, hall lantern 4, locker hide point 3, crew door 2, stair door 3. All prompts allow 8 or 9 studs. No prompt is buried in a wall. |
| 6 | Spawn point not inside geometry | **PASS** (after a fix). `LandingSpawn` is at (0, 4.5, 88), bottom exactly on the deck at y = 4.0, 5 studs clear of the deck edge and 9 studs from the boat. Before: the spawn was at y = 4.6 and overlapped the boat hull, which reached z 91 while the spawn reached z 92. |
| 7 | No light inside a wall or floor | **PASS**. Dock lamp, boat lamp, porch lamp, pump lamp, bench lamp, sign lamp and ledge lamp all sit inside their own brass or metal fitting, on the outside of the wall or on a post. The four station ceiling lamps hang on an 0.8 stud stem below the ceiling at y = 14. The two always-on work lamps hang on a 1.4 stud stem. The hall lantern light is inside the lantern, 7.4 above the floor. The moonlight is a spot on an invisible part at (40, 150, 30), `CanQuery = false`, so it never blocks a raycast. Fixed: the machine room lamp was inside the exhaust stack (moved to (2, 13.4, −34)). |
| 8 | No prop outside the playable area | **PASS**. The map is the island plus the boat and the aerials in the water. The aerial mast at (30, −52) had nothing under it and stood over the sea; it now has a rock plinth from the sea to y = 4. The boat (z 97–123) and the mooring line are the way back and are meant to be in the water. The sea plane has no collision, so a fall off the dock or the ledge edge is caught by the checkpoint code at y < −20. |

### Lighting check (Job 1)

Read from `src/server/LightingSetup.luau`:

| Value | Before | After |
| --- | --- | --- |
| ClockTime | 1.2 | 22.5 |
| Brightness | 0.65 | 2.4 |
| ExposureCompensation | −0.25 | 0.15 |
| Ambient | 24, 30, 36 | 58, 68, 82 |
| OutdoorAmbient | 32, 40, 48 | 82, 96, 114 |
| EnvironmentDiffuseScale | 0.12 | 0.55 |
| EnvironmentSpecularScale | 0.1 | 0.45 |
| FogColor | 38, 47, 54 | 62, 74, 88 |
| FogStart / FogEnd | 10 / 135 | 40 / 330 |
| Atmosphere Density | 0.42 | 0.3 |
| Atmosphere Haze | 1.8 | 1.1 |
| Atmosphere Color | 120, 136, 146 | 150, 166, 180 |
| Bloom | 0.22 intensity, 1.6 threshold | 0.3 intensity, 1.4 threshold |
| Moonlight | none | SpotLight, 125°, range 320, brightness 3.4, 150, 176, 216 |

The dock to the front door is about 118 studs, so with FogStart 40 and
FogEnd 330 the station sits at about 27% fog: visible, still soft.

### After the first play test (dark fix)

Measured mean brightness was 24 on the dock at spawn, 31 on the dock near the
boathouse and 7 inside the boathouse, and the torch only lifted the boathouse
to 9.6. The targets are 25 to 40 outside and above 45 inside with a light on
hand. The values now in `src/server/LightingSetup.luau`:

| Value | Now |
| --- | --- |
| ClockTime | 22.5 (unchanged: still night) |
| Brightness | 3.4 |
| ExposureCompensation | 0.55 |
| Ambient | 104, 114, 132 |
| OutdoorAmbient | 132, 146, 166 |
| EnvironmentDiffuseScale | 0.8 |
| Atmosphere Density / Haze | 0.22 / 0.85 |
| ColorCorrection Brightness | 0.12 |
| ColorCorrection Contrast / Saturation | 0.06 / −0.12 |
| Moonlight brightness | 3.4 |

The torch is unchanged in shape: a SpotLight on the Head. Its numbers are now
Range 90, Angle 70, Brightness 5, DeadBrightness 0.35, and the light hangs on
a small invisible lens part 1.2 studs in front of the face so the head cannot
shadow it. The existing lamps did the rest: the dock lamp 44/3.2, the boat lamp
30/2.2, the path sign 26/2.2, the ledge lamp 28/2.4, the boathouse pump lamp
30/2.4, bench lamp 34/3.0, porch lamp 32/3.0, the hall lantern 42/3.5, the
hall ceiling lamps 32/2.4 and 32/2.2, the machine and radio room lamps 30/2.2,
the two work lamps 30/2.8 and 28/2.6, and the hall wall lamps 26/2.0. No new
light was added.

### After the second play test (too bright)

That fix went too far the other way. The same 0 to 255 scale then read 66.7 on
the dock at spawn with the torch off, 75.1 with it on, 75.6 at the boathouse
door outside, and 93.6 at the pump inside. The designer target is about 35
outside and 50 to 60 inside. ClockTime is still 22.5: the night is unchanged,
and every light level is pulled back by about a third.

| Value | First fix | Now |
| --- | --- | --- |
| Brightness | 3.4 | 2.3 |
| ExposureCompensation | 0.55 | 0.3 |
| Ambient | 104, 114, 132 | 80, 88, 104 |
| OutdoorAmbient | 132, 146, 166 | 104, 116, 134 |
| EnvironmentDiffuseScale | 0.8 | 0.72 |
| Atmosphere Density / Haze | 0.22 / 0.85 | 0.2 / 0.8 |
| ColorCorrection Brightness | 0.12 | 0.07 |
| Moonlight brightness | 3.4 | 2.8 |

The lamps that already existed were lowered a little, with their ranges kept:
dock 44/2.5, boat 30/1.8, path sign 26/1.8, ledge 28/1.9, boathouse pump
28/1.9, bench 34/2.4, porch 32/2.4, hall lantern 42/2.8, hall ceiling 32/1.9
and 32/1.75, machine and radio room 30/1.8, the two work lamps 30/2.2 and
28/2.1, and the hall wall lamps 26/1.6. No light was added or removed.

---

## 4. What this review found wrong

In short: the geometry was built as separate props with no ground under them,
and the route had two real holes.

1. Structural: 24 floating props (pilings missing under the deck and the crane
   apron, legs missing on the bench, the shelf and nine chairs, the locker top,
   the stool, the flywheel, the breaker panel, the fuel valve, the pipe run,
   the radio cable, the aerial mast, the pin post, the route sign, the ledge).
2. Collisions: the boat hull crossed the boardwalk, the boathouse floor was
   buried in the rock, the bridge span was 8 studs too long, the radio dial sat
   inside the console, and six papers stood through the surface they rest on.
3. Route: no ground between the apron and the station door, and no link from
   the west ledge to the station. Both were fixed with one slab each.
4. Doors: both hall rear doors were 5 studs wide, under the 6 stud rule.
5. Light: the world was black. Two rooms (machine room, radio room) had no
   light at all before the generator, so those documents needed the torch.

Not changed on purpose: the story, the puzzle order, the number of documents
and bursts, the Keeper numbers and path, and the two locked doors.

### Asset pass (after this review)

Ten built models replaced ten plain shells: the generator, the pump, the
winch, the radio set, three crates, a rope coil, a drum, a bucket, a lantern
and the Fresnel lens. Four shell parts stay in the world, invisible, because
they carry the puzzle prompts: `Generator`, `PumpHousing`, `WinchPost` and the
`PumpHandle` beside it. No prompt moved, so every reach distance in check 5 is
unchanged. Two notes moved onto the new models: the handover note to x -23.05
(the pump's east face) and the bridge notice to (16.6, 7.0, 31.13) (the
winch's south face). Section 2.8 lists every model position.
