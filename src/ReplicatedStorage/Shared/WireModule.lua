--!strip
--!nocheck
-- WireModule: manage nodes, pins, and connections for a visual calculator.
-- Drop into ReplicatedStorage as a ModuleScript named "WireModule".

local WireModule = {}

--- A Pin belongs to a Node and has a direction (input or output).
--- Wires can only connect an output pin to an input pin.
function WireModule.createPin(node, name, direction, position)
	local pin = {
		Name = name,
		Direction = direction, -- "input" or "output"
		Position = position,   -- Vector3 offset from node origin
		Node = node,
		Connections = {},      -- list of pins this pin is wired to
	}
	node.Pins[name] = pin
	return pin
end

--- A Node is a calculational unit with input/output pins.
function WireModule.createNode(name, position)
	local node = {
		Name = name,
		Position = position, -- Vector3 world position
		Pins = {},
	}
	return node
end

--- Attempt to connect two pins with a wire.
--- Returns true on success, false if the connection is invalid.
function WireModule.connect(pinA, pinB)
	if pinA.Direction ~= "output" or pinB.Direction ~= "input" then
		-- also try reversed order
		if pinA.Direction == "input" and pinB.Direction == "output" then
			pinA, pinB = pinB, pinA
		else
			return false, "Wires must connect an output to an input"
		end
	end

	-- Prevent duplicate connections
	for _, existing in ipairs(pinA.Connections) do
		if existing == pinB then
			return false, "Pins are already connected"
		end
	end

	table.insert(pinA.Connections, pinB)
	table.insert(pinB.Connections, pinA)
	return true
end

--- Remove a connection between two pins.
function WireModule.disconnect(pinA, pinB)
	for i, existing in ipairs(pinA.Connections) do
		if existing == pinB then
			table.remove(pinA.Connections, i)
			break
		end
	end
	for i, existing in ipairs(pinB.Connections) do
		if existing == pinA then
			table.remove(pinB.Connections, i)
			break
		end
	end
end

--- Evaluate the value at a given input pin by pulling from connected outputs.
--- Override `Evaluate` on each node to define its calculation.
function WireModule.evaluatePin(pin)
	local node = pin.Node
	if not node.Evaluate then
		return 0
	end
	return node:Evaluate(pin)
end

return WireModule
