--!strip
--!nocheck
-- WireRenderer: turns WireModule connections into visible Roblox parts.
-- Drop into ReplicatedStorage as a ModuleScript named "WireRenderer".

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local WireModule = require(ReplicatedStorage.Shared:WaitForChild("WireModule"))

local WireRenderer = {}

local WIRE_COLOR = Color3.fromRGB(100, 200, 255)
local WIRE_THICKNESS = 0.08

-- Visual containers
local wiresFolder = workspace:FindFirstChild("Wires")
if not wiresFolder then
	wiresFolder = Instance.new("Folder")
	wiresFolder.Name = "Wires"
	wiresFolder.Parent = workspace
end

local nodesFolder = workspace:FindFirstChild("Nodes")
if not nodesFolder then
	nodesFolder = Instance.new("Folder")
	nodesFolder.Name = "Nodes"
	nodesFolder.Parent = workspace
end

--- Create a visible part for a node and its pins.
function WireRenderer.spawnNode(node)
	local base = Instance.new("Part")
	base.Name = node.Name
	base.Position = node.Position
	base.Size = Vector3.new(2, 2, 1)
	base.Color = Color3.fromRGB(60, 60, 70)
	base.Anchored = true
	base.Parent = nodesFolder

	-- Label
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 0.3, 0)
	label.Position = UDim2.new(0, 0, 0, 0)
	label.BackgroundTransparency = 1
	label.Text = node.Name
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Font = Enum.Font.GothamBold
	label.Parent = base

	-- Spawn pin visuals
	for pinName, pin in pairs(node.Pins) do
		local pinPart = Instance.new("Part")
		pinPart.Name = pinName
		pinPart.Size = Vector3.new(0.3, 0.3, 0.3)
		pinPart.Position = node.Position + pin.Position
		pinPart.Anchored = true
		pinPart.Color = pin.Direction == "output"
			and Color3.fromRGB(255, 180, 60)
			or Color3.fromRGB(80, 220, 120)
		pinPart.Parent = base
		pin.Visual = pinPart
	end

	node.Visual = base
	return base
end

--- Create a visible wire between two connected pins.
function WireRenderer.spawnWire(pinA, pinB)
	local posA = pinA.Visual and pinA.Visual.Position or (pinA.Node.Position + pinA.Position)
	local posB = pinB.Visual and pinB.Visual.Position or (pinB.Node.Position + pinB.Position)

	local length = (posB - posA).Magnitude
	local midPoint = (posA + posB) / 2
	local direction = (posB - posA).Unit

	local wire = Instance.new("Part")
	wire.Name = "Wire"
	wire.Size = Vector3.new(WIRE_THICKNESS, WIRE_THICKNESS, length)
	wire.Position = midPoint
	wire.Color = WIRE_COLOR
	wire.Anchored = true
	wire.CanCollide = false
	wire.Material = Enum.Material.Neon
	wire.Parent = wiresFolder

	-- Orient the wire to point from A to B
	local lookDirection = CFrame.lookAt(midPoint, midPoint + direction)
	wire.CFrame = lookDirection * CFrame.new(0, 0, -length / 2)

	pinA.WireVisual = pinA.WireVisual or {}
	pinB.WireVisual = pinB.WireVisual or {}
	table.insert(pinA.WireVisual, wire)
	table.insert(pinB.WireVisual, wire)

	return wire
end

--- Remove a wire visual between two pins.
function WireRenderer.removeWire(pinA, pinB)
	if pinA.WireVisual then
		for i, wire in ipairs(pinA.WireVisual) do
			if wire then
				wire:Destroy()
				table.remove(pinA.WireVisual, i)
				break
			end
		end
	end
	if pinB.WireVisual then
		for i, wire in ipairs(pinB.WireVisual) do
			if wire then
				wire:Destroy()
				table.remove(pinB.WireVisual, i)
				break
			end
		end
	end
end

--- Render all existing connections in the given nodes.
function WireRenderer.renderAll(nodes)
	for _, node in ipairs(nodes) do
		if not node.Visual then
			WireRenderer.spawnNode(node)
		end
		for _, pin in pairs(node.Pins) do
			for _, connected in ipairs(pin.Connections) do
				-- only render output->input to avoid duplicates
				if pin.Direction == "output" then
					WireRenderer.spawnWire(pin, connected)
				end
			end
		end
	end
end

return WireRenderer
