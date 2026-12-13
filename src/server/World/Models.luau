--[[
	Models.luau

	Stands the ten built models from `assets/models/` in the island, and hides
	the plain part shells they replace. The models are built by
	`tools/model_*.py` and converted by `tools/build_rbxm.py`; they come into
	the place through the Rojo tree at ReplicatedStorage.Assets.Models.

	Every model was built at the origin, centred on X and Z with its bottom
	face at y = 0, so place() only has to scale it, turn it, and drop it so the
	bottom face sits exactly on the surface below.

	Sizes printed by the export scripts (studs, before scaling), after the
	Chapter 1 detail pass. Every model is built with 90 to 250 parts, one
	root part that collides, and nothing thinner than 0.05 studs:

	  WoodenCrate             2.13 x 1.64 x 2.11
	  OilDrum                 1.47 x 3.10 x 1.47
	  CoiledRope              2.06 x 0.57 x 2.01
	  CoalBucket              1.23 x 1.45 x 1.26
	  Lantern                 0.98 x 1.87 x 0.92
	  WaterPump               2.90 x 2.02 x 1.95
	  DieselGenerator         5.92 x 3.91 x 2.89
	  DockWinch              10.04 x 8.05 x 6.30
	  MaritimeRadioReceiver   1.99 x 0.99 x 1.07
	  FresnelLens             5.96 x 6.16 x 5.96

	The prompt parts stay: the crank handle, the fuel valve, the pump housing,
	the winch post and the fuse socket keep their prompts and their positions.
	Only their plain boxes are hidden, so every puzzle still works.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Models = {}

local source = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Models")

local function clone(name)
	local template = source:FindFirstChild(name)
	if not template then
		warn("[BEACON NINE] Missing model in ReplicatedStorage.Assets.Models: " .. name)
		return nil
	end
	return template:Clone()
end

--- Find a part by name anywhere under the island. Used to hide shells.
local function find(root, name)
	return root:FindFirstChild(name, true)
end

--- Hide a placeholder part. It keeps its prompt, so it still works.
local function hide(part)
	if not part then
		return
	end
	part.Transparency = 1
	part.CanCollide = false
	part.CanQuery = false
	part.CastShadow = false
end

--- Scale, turn and stand a model on a surface.
--- position.Y is the height of the surface the model must stand on.
function Models.place(model, name, position, rotY, scale, parent)
	if not model then
		return nil
	end

	model.Name = name or model.Name
	if scale and scale ~= 1 then
		model:ScaleTo(scale)
	end

	model:PivotTo(CFrame.new(position) * CFrame.Angles(0, math.rad(rotY or 0), 0))

	-- GetBoundingBox() is axis aligned, so this works for a turned model too.
	local box, size = model:GetBoundingBox()
	model:PivotTo(model:GetPivot() + Vector3.new(
		position.X - box.Position.X,
		position.Y - (box.Position.Y - size.Y / 2),
		position.Z - box.Position.Z
	))

	model.Parent = parent
	return model
end

--- Place every model. Call after the island folders exist.
function Models.build(root, refs)
	local placed = Instance.new("Folder")
	placed.Name = "Models"
	placed.Parent = root

	------------------------------------------------------------------ the dock
	-- Three unloading crates on the crane apron, where the plain
	-- SupplyCrate boxes used to be. Base y = 4.0 is the apron top.
	Models.place(clone("WoodenCrate"), "SupplyCrateA", Vector3.new(13.3, 4.0, 81), 0, 1.9, placed)
	Models.place(clone("WoodenCrate"), "SupplyCrateB", Vector3.new(13.6, 4.0, 76), 0, 1.9, placed)
	Models.place(clone("WoodenCrate"), "SupplyCrateC", Vector3.new(13.9, 4.0, 71), 0, 1.9, placed)

	-- Coiled rope by the crane foot, and an oil drum on the boardwalk, west
	-- of the spawn: x -5.4 puts it clear of the spawn slab and the rail post.
	Models.place(clone("CoiledRope"), "CoiledRope", Vector3.new(9.5, 4.0, 70.5), 0, 1.4, placed)
	Models.place(clone("OilDrum"), "OilDrum", Vector3.new(-5.4, 4.0, 84), 0, 1.3, placed)

	------------------------------------------------------------------ the path
	-- A spare storm lantern at the split, beside the sign post and its lamp.
	Models.place(clone("Lantern"), "SpareLantern", Vector3.new(4.4, 4.4, 37.5), 0, 1.4, placed)

	------------------------------------------------------------- the boathouse
	-- The hand pump, in the same slot as the old housing: 3 wide became 5.8,
	-- and the top face is at y = 8.04, as the housing was. The housing part
	-- stays as the prompt holder; only its box is hidden.
	hide(find(root, "PumpHousing"))
	hide(find(root, "PumpHandle"))
	Models.place(clone("WaterPump"), "HandPump", Vector3.new(-26, 4, 46), 0, 2.0, placed)

	---------------------------------------------------------- the station yard
	-- The drum winch for the footbridge. The rock starts at z = 31, so the
	-- base plate sits from z 31.2 to 35.2 and nothing overhangs the gully.
	hide(find(root, "WinchPost"))
	hide(find(root, "WinchDrum"))
	hide(find(root, "WinchCrank"))
	-- x 16.6 keeps the base plate clear of the gravel approach, which ends
	-- at x = 13, and z 31.19 is the rock edge, so nothing hangs over the gully.
	Models.place(clone("DockWinch"), "BridgeWinch", Vector3.new(16.6, 4, 33.2), 0, 0.65, placed)

	-------------------------------------------------------------- machine room
	-- Diesel generator, turned so its 7.56 stud length runs north with the
	-- old 9 stud block. The east face lands at x = 4.7, where the flywheel
	-- and the crank handle already are, so the crank stays on the casing.
	-- The grate top is y = 4.2.
	hide(find(root, "Generator"))
	hide(find(root, "GeneratorTop"))
	hide(find(root, "ExhaustStack"))
	Models.place(clone("DieselGenerator"), "DieselGenerator", Vector3.new(2.86, 4.2, -40), 90, 1.279, placed)

	-- Coal bucket beside the fuel tank, on the grate.
	Models.place(clone("CoalBucket"), "CoalBucket", Vector3.new(-0.4, 4.2, -43.0), 0, 1.3, placed)

	-- Fresnel lens in store at the foot of the sealed lantern stair. There is
	-- no lantern room in Chapter 1 (the stair is barricaded for Chapter 3),
	-- so the lens waits here, on the grate, against the east bulkhead.
	Models.place(clone("FresnelLens"), "FresnelLens", Vector3.new(11.3, 4.2, -44.5), 0, 0.55, placed)

	----------------------------------------------------------------- radio room
	-- The receiver stands on the operating bench (the old console top, y 8.65)
	-- and faces south into the room. Scaled 2.5 it is 4.90 x 2.48 x 2.60: it
	-- ends at x 26.45, so it clears the power switch at x 26.5..27.5, and at
	-- z -47.3 it clears the north wall at -47.5.
	Models.place(clone("MaritimeRadioReceiver"), "RadioReceiver", Vector3.new(24, 8.65, -46), 0, 2.5, placed)

	refs.PlacedModels = placed
end

return Models
