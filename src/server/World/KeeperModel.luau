--[[
	KeeperModel.luau

	Builds the Keeper out of plain parts. It has no Humanoid, no health and no
	attacks: the server just moves it. It is anchored, so pushing it does
	nothing, and it cannot be killed.

	Height is about 9 studs, which is taller than every door in the station.
	It is almost black with a cold rim, so it reads as a shape in the fog.
]]

local Make = require(script.Parent.Make)

local KeeperModel = {}

function KeeperModel.build(parent)
	local model = Instance.new("Model")
	model.Name = "Keeper"

	local body = Make.box(model, "Body", Vector3.new(2.2, 5.4, 1.5), Vector3.new(0, 5.2, 0), Color3.fromRGB(12, 15, 17), Enum.Material.Fabric)
	body.CanCollide = false
	body.CastShadow = true

	local head = Make.box(model, "Head", Vector3.new(1.5, 1.9, 1.3), Vector3.new(0, 8.7, 0), Color3.fromRGB(14, 17, 19), Enum.Material.Fabric)
	head.CanCollide = false

	-- A narrow skull, longer than it is wide. No face, only two pale points.
	local brow = Make.box(model, "Brow", Vector3.new(1.6, 0.5, 1.4), Vector3.new(0, 9.2, 0.05), Color3.fromRGB(9, 11, 13), Enum.Material.Fabric)
	brow.CanCollide = false

	for _, side in ipairs({ -1, 1 }) do
		local eye = Make.box(model, "Eye", Vector3.new(0.18, 0.18, 0.1), Vector3.new(side * 0.34, 8.7, -0.66), Color3.fromRGB(206, 216, 214), Enum.Material.Neon)
		eye.CanCollide = false
	end

	-- Shoulders and long arms. The arms hang past where knees should be.
	local shoulders = Make.box(model, "Shoulders", Vector3.new(4.6, 0.9, 1.3), Vector3.new(0, 7.6, 0), Color3.fromRGB(11, 14, 16), Enum.Material.Fabric)
	shoulders.CanCollide = false

	for _, side in ipairs({ -1, 1 }) do
		local arm = Make.box(model, "Arm", Vector3.new(0.65, 5.8, 0.65), Vector3.new(side * 1.9, 4.4, 0), Color3.fromRGB(12, 15, 17), Enum.Material.Fabric)
		arm.CFrame = CFrame.new(side * 1.9, 4.7, 0) * CFrame.Angles(0, 0, side * math.rad(4))
		arm.CanCollide = false
	end

	-- Coat: a ragged skirt of cloth, wider at the bottom.
	local coat = Make.box(model, "Coat", Vector3.new(3.2, 3.4, 1.9), Vector3.new(0, 2.2, 0), Color3.fromRGB(10, 13, 15), Enum.Material.Fabric)
	coat.CanCollide = false

	local hem = Make.box(model, "Hem", Vector3.new(4, 0.7, 2.4), Vector3.new(0, 0.5, 0), Color3.fromRGB(9, 11, 13), Enum.Material.Fabric)
	hem.CanCollide = false

	-- Drag lines behind it, so its movement in fog is readable.
	for i = 1, 2 do
		local trail = Make.box(model, "Trail" .. i, Vector3.new(1.4, 0.12, 3), Vector3.new((i - 1.5) * 0.9, 0.15, 1.6), Color3.fromRGB(9, 11, 13), Enum.Material.Fabric)
		trail.CanCollide = false
		trail.Transparency = 0.45
	end

	model.PrimaryPart = body
	model.WorldPivot = CFrame.new(0, 0, 0)
	model.Parent = parent
	return model
end

return KeeperModel
