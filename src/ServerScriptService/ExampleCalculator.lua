--!strip
--!nocheck
-- ExampleCalculator: builds a simple calculator with nodes and wires.
-- Drop into ServerScriptService as a Script named "ExampleCalculator".

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local WireModule = require(ReplicatedStorage.Shared:WaitForChild("WireModule"))
local WireRenderer = require(ReplicatedStorage.Shared:WaitForChild("WireRenderer"))

-- Build a simple addition calculator:
-- [Number A] --\
--               [Add] -- [Result]
-- [Number B] --/

local nodes = {}

-- Number node A
local nodeA = WireModule.createNode("NumberA", Vector3.new(0, 5, 0))
WireModule.createPin(nodeA, "Value", "output", Vector3.new(1, 0, 0))
nodeA.Value = 10 -- current value of this node
nodeA.Evaluate = function(self, pin)
	return self.Value
end
table.insert(nodes, nodeA)

-- Number node B
local nodeB = WireModule.createNode("NumberB", Vector3.new(0, 5, 4))
WireModule.createPin(nodeB, "Value", "output", Vector3.new(1, 0, 0))
nodeB.Value = 20
nodeB.Evaluate = function(self, pin)
	return self.Value
end
table.insert(nodes, nodeB)

-- Add node (two inputs, one output)
local nodeAdd = WireModule.createNode("Add", Vector3.new(6, 5, 2))
WireModule.createPin(nodeAdd, "A", "input", Vector3.new(-1, 0.5, 0))
WireModule.createPin(nodeAdd, "B", "input", Vector3.new(-1, -0.5, 0))
WireModule.createPin(nodeAdd, "Result", "output", Vector3.new(1, 0, 0))
nodeAdd.Evaluate = function(self, pin)
	if pin.Name == "Result" then
		local a = WireModule.evaluatePin(self.Pins.A)
		local b = WireModule.evaluatePin(self.Pins.B)
		return a + b
	end
	return 0
end
table.insert(nodes, nodeAdd)

-- Result display node
local nodeResult = WireModule.createNode("Result", Vector3.new(12, 5, 2))
WireModule.createPin(nodeResult, "In", "input", Vector3.new(-1, 0, 0))
nodeResult.Evaluate = function(self, pin)
	return WireModule.evaluatePin(self.Pins.In)
end
table.insert(nodes, nodeResult)

-- Connect everything
WireModule.connect(nodeA.Pins.Value, nodeAdd.Pins.A)
WireModule.connect(nodeB.Pins.Value, nodeAdd.Pins.B)
WireModule.connect(nodeAdd.Pins.Result, nodeResult.Pins.In)

-- Render all nodes and wires
WireRenderer.renderAll(nodes)

-- Print the computed result
print("Calculator result:", WireModule.evaluatePin(nodeResult.Pins.In))
